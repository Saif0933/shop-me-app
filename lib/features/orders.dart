import '../shared/ui.dart';

class Orders extends StatefulWidget {
  const Orders({super.key});
  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  String filter = 'Active';
  int limit = 8;
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final items = s
        .rows('orders')
        .where(
          (o) =>
              ['Delivered', 'Cancelled'].contains(o['status']) ==
              (filter == 'Past'),
        );
    return Frame(
      'Orders',
      page([
        if (s.pending != null)
          nav(
            context,
            'Check pending payment',
            "/checkout/status/${s.pending!['id']}",
          ),
        if (s.failed != null)
          nav(context, 'Payment failed', "/checkout/failed/${s.failed!['id']}"),
        choices(
          ['Active', 'Past'],
          filter,
          (v) => setState(() {
            filter = v;
            limit = 8;
          }),
        ),
        gap,
        if (items.isEmpty) Text('No ${filter.toLowerCase()} orders.'),
        for (final o in items.take(limit))
          panel([
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Photo(
                o['lines'][0]['image'],
                o['lines'][0]['name'],
                size: 48,
              ),
              title: Text(o['id']),
              subtitle: Text(day(o['time'])),
              onTap: () => context.push("/orders/${o['id']}"),
            ),
            pair(o['status'], money(o['bill']['Total']), bold: true),
            nav(context, 'View order', "/orders/${o['id']}"),
          ]),
        if (items.length > limit)
          secondary('More orders', () => setState(() => limit += 8)),
      ]),
    );
  }
}

const steps = Store.stages;

class OrderView extends StatelessWidget {
  final Json order;
  const OrderView(this.order, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop, o = order;
    final path = "/orders/${o['id']}";
    final lines = List<Json>.from(o['lines']);
    return Frame(
      o['id'],
      page([
        Text(o['status'], style: title),
        Text(day(o['time'])),
        nav(
          context,
          'Track order',
          '$path/track',
          Icons.local_shipping_outlined,
        ),
        for (final l in lines)
          panel([
            Row(
              children: [
                Photo(l['image'], l['name'], size: 64),
                gap,
                Expanded(child: Text(l['name'], style: strong)),
              ],
            ),
            pair("${l['options']} × ${l['qty']}", money(l['price'] * l['qty'])),
            Text(
              "${s.lineStatus(o, l)}${l['used'] > 0 ? ' · ${l['used']} in requests' : ''}",
            ),
            if (!l['returnable'])
              const Text(
                'Final sale · Not eligible for return',
                style: caption,
              ),
            link("Reorder at ${money(s.sku(l['id']).price)}", () async {
              if (!await confirm(
                    context,
                    'Add one at the current price?',
                    'Add to bag',
                  ) ||
                  !context.mounted) {
                return;
              }
              context.say(
                s.add(s.sku(l['id']))
                    ? 'Added to bag'
                    : 'Unavailable. Check stock or pending payment.',
              );
            }),
          ]),
        for (final entry in {
          'cancel': 'Cancel items',
          'return': 'Return or exchange',
          'review': 'Write a review',
        }.entries)
          if (lines.any((l) => s.eligible(o, l, entry.key)))
            nav(context, entry.value, '$path/${entry.key}'),
        for (final r in s.rows('requests').where((r) => r['order'] == o['id']))
          nav(context, "${r['kind']} · ${r['id']}", "/requests/${r['id']}"),
        panel([
          Text(addressText(o['address'])),
          gap,
          pair(o['method'], o['payment']),
          if ((o['gift'] ?? '') != '') Text("Gift · ${o['gift']}"),
        ]),
        billView(o['bill']),
        nav(context, 'Get help', "/help?order=${o['id']}"),
      ]),
    );
  }
}

class Tracking extends StatelessWidget {
  final Json order;
  const Tracking(this.order, {super.key});
  @override
  Widget build(BuildContext context) {
    final o = order, s = context.shop;
    int date(Json line, int i) => i == 0
        ? o['time']
        : line['events'] != null
        ? line['events'][i - 1]
        : i == 4
        ? o['delivered']
        : o['time'] + i * 18000000;
    return Frame(
      'Tracking',
      page([
        for (final (index, line) in List<Json>.from(o['lines']).indexed)
          panel([
            Text("Shipment · SH-${o['id']}-${index + 1}", style: strong),
            Text(line['name']),
            if (s.lineStatus(o, line) == 'Cancelled')
              const Text('Cancelled before dispatch')
            else ...[
              if (line['delay'] != null)
                note(line['delay'])
              else if (s.lineStatus(o, line) != 'Delivered')
                const Text('Demo estimate · 3–5 working days'),
              for (final (i, step) in steps.indexed)
                ListTile(
                  leading: Icon(
                    i <= steps.indexOf(s.lineStatus(o, line))
                        ? Icons.check_circle_outline
                        : Icons.circle_outlined,
                  ),
                  title: Text(step),
                  subtitle: i <= steps.indexOf(s.lineStatus(o, line))
                      ? Text(day(date(line, i)))
                      : null,
                ),
              if (s.lineStatus(o, line) != 'Delivered')
                secondary(
                  'Advance demo shipment',
                  s.offline ? null : () => s.advance(o['id'], line['id']),
                ),
            ],
          ]),
      ]),
    );
  }
}

class OrderAction extends StatefulWidget {
  final Json order;
  final String kind;
  const OrderAction(this.order, this.kind, {super.key});
  @override
  State<OrderAction> createState() => _OrderActionState();
}

class _OrderActionState extends State<OrderAction> {
  String? item, reason, replacement;
  int quantity = 1, stars = 0;
  String comment = '', message = '';
  bool sending = false;
  @override
  Widget build(BuildContext context) {
    final s = context.shop, o = widget.order, kind = widget.kind;
    final review = kind == 'review', returning = kind == 'return';
    final lines = List<Json>.from(o['lines']);
    final l = lines.where((l) => l['id'] == item).firstOrNull;
    final pickup = s.selected ?? o['address'];
    final alternatives = l == null
        ? <Sku>[]
        : s
              .owner(item!)
              .variants
              .where(
                (v) =>
                    v.size != s.sku(item!).size &&
                    v.finish == s.sku(item!).finish &&
                    v.stock >= quantity,
              )
              .toList();
    Future<void> submit() async {
      if (l == null || sending) return;
      if (review) {
        if (s.review(o, l, stars, comment)) {
          context.back();
          context.say('Thank you. Review submitted.');
        } else {
          setState(
            () => message =
                'Choose 1–5 stars and check eligibility or connection.',
          );
        }
        return;
      }
      if (reason == null) {
        setState(() => message = 'Choose a reason.');
        return;
      }
      sending = true;
      final yes = await confirm(
        context,
        "Submit for $quantity × ${l['name']}?",
        "Confirm",
      );
      sending = false;
      if (!yes || !context.mounted) return;
      final ref = s.request(
        o['id'],
        item!,
        kind,
        quantity,
        reason!,
        replacement: replacement,
        pickup: returning ? pickup : null,
      );
      if (ref == null) {
        setState(
          () => message = 'Could not submit. Check eligibility and connection.',
        );
      } else {
        context.replace('/requests/$ref');
      }
    }

    return Frame(
      review
          ? 'Review'
          : returning
          ? 'Return or exchange'
          : 'Cancellation',
      page([
        const Text('Choose an item', style: head),
        for (final line in lines)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(line['name']),
            enabled: s.eligible(o, line, kind),
            trailing: Icon(
              item == line['id'] ? Icons.check_circle : Icons.circle_outlined,
            ),
            subtitle: Text(
              !s.eligible(o, line, kind)
                  ? returning && !line['returnable']
                        ? 'Final sale · Return restricted'
                        : 'No eligible items remaining'
                  : line['options'],
            ),
            onTap: () => setState(() {
              item = line['id'];
              quantity = 1;
              replacement = null;
              message = '';
            }),
          ),
        if (l != null) ...[
          if (review) ...[
            const Text('Your rating', style: strong),
            Wrap(
              children: [
                for (var i = 1; i <= 5; i++)
                  action(
                    '$i stars',
                    i <= stars ? Icons.star : Icons.star_outline,
                    () => setState(() => stars = i),
                  ),
              ],
            ),
            entry(
              'Review (optional)',
              (v) => comment = v,
              lines: 3,
              required: false,
            ),
          ] else ...[
            const Text('Quantity', style: strong),
            choices(
              [for (int i = 1; i <= s.available(l); i++) '$i'],
              '$quantity',
              (v) => setState(() {
                quantity = int.parse(v);
                replacement = null;
              }),
            ),
            const Text('Reason', style: strong),
            choices(
              ['Changed my mind', 'Wrong size', 'Other'],
              reason,
              (v) => setState(() => reason = v),
            ),
            if (returning) ...[
              Text(
                "Request by ${day((l['delivered'] ?? o['delivered']) + 604800000)}",
              ),
              if (alternatives.isNotEmpty) ...[
                const Text(
                  'Return or exchange for another size',
                  style: strong,
                ),
                choices(
                  ['Return', ...alternatives.map((v) => v.size)],
                  replacement == null ? 'Return' : s.sku(replacement!).size,
                  (v) => setState(
                    () => replacement = alternatives
                        .where((a) => a.size == v)
                        .firstOrNull
                        ?.id,
                  ),
                ),
              ],
              gap,
              const Text('Pickup address', style: strong),
              Text(addressText(pickup)),
              nav(context, 'Change pickup address', '/addresses'),
            ],
            pair(
              'Estimated refund',
              money(
                replacement != null || o['payment'] != 'Paid'
                    ? 0
                    : s.refund(o, l, quantity),
              ),
              bold: true,
            ),
          ],
          if (message != '') note(message),
          gap,
          primary(review ? 'Submit review' : 'Submit request', submit),
        ],
      ]),
    );
  }
}

class RequestView extends StatelessWidget {
  final Json request;
  const RequestView(this.request, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop, r = request;
    final phases = [
      'Submitted',
      'Approved',
      if (r['kind'] != 'Cancellation') ...['Pickup', 'Inspection'],
      if (r['replacement'] != null)
        'Replacement dispatched'
      else if (r['refund'] > 0)
        'Refund issued'
      else
        'Closed',
    ];
    return Frame(
      r['id'],
      page([
        Text(r['kind'], style: title),
        Text("${r['qty']} × ${s.owner(r['sku']).name}"),
        Text(r['reason']),
        if (r['replacement'] != null)
          Text('New size · ${s.sku(r['replacement']).size}'),
        pair('Refund', money(r['refund'])),
        for (final (i, step) in phases.indexed)
          ListTile(
            leading: Icon(
              i <= r['step'] ? Icons.check_circle : Icons.circle_outlined,
            ),
            title: Text(step),
          ),
        if (r['step'] < phases.length - 1)
          secondary('Advance demo status', () {
            r['step']++;
            s.changed();
          }),
        nav(context, 'Get help', "/help?order=${r['order']}"),
      ]),
    );
  }
}
