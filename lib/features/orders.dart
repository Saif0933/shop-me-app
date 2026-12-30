import 'dart:async';
import '../shared/service_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:intl/intl.dart';
import '../shared/brand_header.dart';
import '../shared/order_ui.dart';
import '../shared/ui.dart';

part 'orders_screen.dart';
part 'delivered_order.dart';
part 'order_review.dart';
part 'return_order.dart';

const steps = Store.stages;

Future<void> _reorder(BuildContext context, String sku) async {
  final s = context.read;
  final variant = s.sku(sku);
  final accepted = await confirm(
    context,
    'Add ${s.owner(sku).name} (${variant.label}) for ${money(variant.price)}?',
    'Add to bag',
  );
  if (!context.mounted || !accepted) return;
  context.say(
    s.add(s.sku(sku))
        ? 'Added to bag'
        : 'Unavailable. Check stock or pending payment.',
  );
}

class OrderView extends StatelessWidget {
  final Json order;
  const OrderView(this.order, {super.key});
  @override
  Widget build(BuildContext context) {
    return _ReturnWindow(order, (c) => _details(c));
  }

  Widget _details(BuildContext context) {
    final s = context.shop, o = order;
    if (o['status'] == 'Delivered') return _DeliveredOrder(o);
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
            link(
              "Reorder at ${money(s.sku(l['id']).price)}",
              () => _reorder(context, l['id']),
            ),
          ]),
        for (final entry in {
          'cancel': 'Cancel items',
          'return': 'Return or exchange',
        }.entries)
          if (lines.any((l) => s.eligible(o, l, entry.key)))
            nav(context, entry.value, '$path/${entry.key}'),
        if (lines.any((l) => s.eligible(o, l, 'review')))
          ListTile(
            title: const Text('Write a review'),
            leading: const Icon(CupertinoIcons.star),
            onTap: () => showOrderReview(context, o),
          ),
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
  String? item, reason;
  int quantity = 1;
  String message = '';
  bool sending = false;
  @override
  Widget build(BuildContext context) {
    final s = context.shop, o = widget.order, kind = widget.kind;
    if (kind == 'return') return _ReturnOrder(o);
    // Legacy links still open the review form directly.
    if (kind == 'review') {
      return Scaffold(
        backgroundColor: orderCream,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: _ReviewPanel(o, (submitted) {
                if (submitted) context.say('Thank you. Review submitted.');
                context.back();
              }),
            ),
          ),
        ),
      );
    }
    final lines = List<Json>.from(o['lines']);
    final l = lines.where((l) => l['id'] == item).firstOrNull;
    Future<void> submit() async {
      if (l == null || sending) return;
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
      final ref = s.request(o['id'], item!, kind, quantity, reason!);
      if (ref == null) {
        setState(
          () => message = 'Could not submit. Check eligibility and connection.',
        );
      } else {
        context.replace('/requests/$ref');
      }
    }

    return Frame(
      'Cancellation',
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
                  ? 'No eligible items remaining'
                  : line['options'],
            ),
            onTap: () => setState(() {
              item = line['id'];
              quantity = 1;
              message = '';
            }),
          ),
        if (l != null) ...[
          const Text('Quantity', style: strong),
          choices(
            [for (int i = 1; i <= s.available(l); i++) '$i'],
            '$quantity',
            (v) => setState(() {
              quantity = int.parse(v);
            }),
          ),
          const Text('Reason', style: strong),
          choices(
            ['Changed my mind', 'Wrong size', 'Other'],
            reason,
            (v) => setState(() => reason = v),
          ),
          pair(
            'Estimated refund',
            money(o['payment'] != 'Paid' ? 0 : s.refund(o, l, quantity)),
            bold: true,
          ),
          if (message != '') note(message),
          gap,
          primary('Submit request', submit),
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
