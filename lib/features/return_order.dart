part of 'orders.dart';

// Refresh at the next item's deadline, even if the screen is left open.
class _ReturnWindow extends StatefulWidget {
  final Json order;
  final WidgetBuilder builder;
  const _ReturnWindow(this.order, this.builder);

  @override
  State<_ReturnWindow> createState() => _ReturnWindowState();
}

class _ReturnWindowState extends State<_ReturnWindow> {
  Timer? timer;
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onResume: refresh);
  }

  void refresh() => setState(() {});

  @override
  void dispose() {
    timer?.cancel();
    lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final now = s.now;
    int? next;
    for (final line in widget.order['lines']) {
      final end = s.returnDeadline(widget.order, line);
      if (end == null || end <= now) continue;
      final start = end - returnPeriod.inMilliseconds;
      final boundary = now < start ? start : end;
      if (next == null || boundary < next) next = boundary;
    }
    timer?.cancel();
    if (next != null) {
      timer = Timer(Duration(milliseconds: next - now), refresh);
    }
    return widget.builder(context);
  }
}

class _OrderItemChoice extends StatelessWidget {
  final Json line;
  final Widget? trailing;
  final String? unavailable;
  final bool selected;
  final VoidCallback? onTap;
  const _OrderItemChoice(
    this.line, {
    this.trailing,
    this.unavailable,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final compact = context.scale > 1.4 || context.width < 360;
    return Semantics(
      selected: onTap == null ? null : selected,
      child: serviceCard(
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: compact ? 54 : 70,
                child: OrderPhoto(line['image'], line['name']),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line['name'],
                    style: orderHeading(
                      17,
                      color: unavailable == null ? orderWine : muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unavailable ??
                        "${line['options']}   •   Qty ${line['qty']}",
                    style: orderDetail(14),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
        onTap: onTap,
        selected: selected,
      ),
    );
  }
}

class _ReturnOrder extends StatefulWidget {
  final Json order;
  const _ReturnOrder(this.order);

  @override
  State<_ReturnOrder> createState() => _ReturnOrderState();
}

class _ReturnOrderState extends State<_ReturnOrder> {
  String? item, reason, replacement, error;
  int quantity = 1;
  bool sending = false;

  @override
  void initState() {
    super.initState();
    final s = context.read;
    item = List<Json>.from(
      widget.order['lines'],
    ).where((l) => s.eligible(widget.order, l, 'return')).firstOrNull?['id'];
  }

  void choose(String id) => setState(() {
    item = id;
    quantity = 1;
    replacement = reason = error = null;
  });

  Future<void> submit(Json line, Json pickup) async {
    if (sending || reason == null) return;
    final s = context.read;
    final action = replacement == null ? 'Return' : 'Exchange';
    final size = replacement == null
        ? ''
        : ' for size ${s.sku(replacement!).size}';
    sending = true;
    final yes = await confirm(
      context,
      "$action $quantity × ${line['name']}$size?",
      'Confirm',
    );
    sending = false;
    if (!mounted || !yes) return;
    final ref = s.request(
      widget.order['id'],
      line['id'],
      'return',
      quantity,
      reason!,
      replacement: replacement,
      pickup: pickup,
    );
    if (ref == null) {
      setState(
        () => error = s.offline
            ? 'Offline. Reconnect and retry.'
            : 'Check item availability and the return deadline.',
      );
    } else {
      context.replace('/requests/$ref');
    }
  }

  @override
  Widget build(BuildContext context) => _ReturnWindow(widget.order, buildForm);

  Widget buildForm(BuildContext context) {
    final s = context.shop;
    final order = widget.order;
    final lines = List<Json>.from(order['lines']);
    final eligible = lines.where((l) => s.eligible(order, l, 'return'));
    final selected = eligible.where((l) => l['id'] == item).firstOrNull;
    final pickup = s.selected ?? order['address'];
    void help() => context.push("/help?order=${order['id']}");
    final deadline = selected == null
        ? null
        : s.returnDeadline(order, selected);
    final date = deadline == null
        ? null
        : DateFormat(
            'd MMM y  ·  h:mm a',
            Config.locale,
          ).format(DateTime.fromMillisecondsSinceEpoch(deadline));
    String? unavailable(Json line) {
      if (s.lineStatus(order, line) != 'Delivered') {
        return s.lineStatus(order, line);
      }
      if (line['returnable'] != true) return 'Final sale · Not eligible';
      if (s.available(line) == 0) return 'Already requested';
      if (!s.eligible(order, line, 'return')) return 'Return window closed';
      return null;
    }

    return ServicePage(
      'Return or exchange',
      [
        ServiceBanner(
          CupertinoIcons.calendar,
          "Order #${order['id']}",
          date == null
              ? 'Returns within ${returnPeriod.inDays} days of delivery'
              : 'Request by $date',
        ),
        serviceTitle('Choose an item'),
        for (final l in lines) ...[
          _OrderItemChoice(
            l,
            selected: selected == l,
            unavailable: unavailable(l),
            onTap: eligible.contains(l)
                ? () {
                    if (selected != l) choose(l['id']);
                  }
                : null,
            trailing: eligible.contains(l)
                ? Icon(
                    selected == l
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: _wine,
                  )
                : null,
          ),
          const SizedBox(height: 8),
        ],
        if (selected == null) ...[
          Text(
            eligible.isEmpty
                ? 'No items are available for return or exchange.'
                : 'Select an eligible item to continue.',
            style: orderDetail(15),
          ),
          const SizedBox(height: 16),
          serviceSubmit('Get help', help, icon: Icons.headset_mic_outlined),
        ] else ...[
          if (s.available(selected) > 1) ...[
            serviceTitle('Quantity'),
            serviceOptions(
              [for (int n = 1; n <= s.available(selected); n++) '$n'],
              '$quantity',
              (v) => setState(() {
                quantity = int.parse(v);
                replacement = null;
              }),
            ),
          ],
          ...requestType(s, selected),
          serviceTitle('Reason'),
          serviceOptions(
            const ['Changed my mind', 'Wrong size', 'Other'],
            reason,
            (v) => setState(() {
              reason = v;
              error = null;
            }),
          ),
          serviceTitle('Pickup address'),
          serviceCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: _wine),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(pickup['Recipient'], style: orderHeading(17)),
                    ),
                    TextButton(
                      onPressed: () => context.push('/addresses'),
                      child: Text(
                        'Change',
                        style: orderHeading(15, color: _wine),
                      ),
                    ),
                  ],
                ),
                Text(
                  addressText({...pickup, 'Recipient': null, 'Mobile': null}),
                  style: orderDetail(14),
                ),
                if (maskedAddressPhone(pickup) case final phone?)
                  Text(phone, style: orderDetail(14)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Text(
                replacement == null ? 'Estimated refund' : 'Replacement size',
                style: orderHeading(18),
              ),
              Text(
                replacement == null
                    ? money(
                        order['payment'] == 'Paid'
                            ? s.refund(order, selected, quantity)
                            : 0,
                      )
                    : s.sku(replacement!).size,
                style: orderHeading(22, color: _wine),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (error != null) note(error!),
          serviceSubmit(
            'Submit request',
            reason == null ? null : () => submit(selected, pickup),
          ),
          const SizedBox(height: 10),
          Text(
            'Keep your item unused with the original tags attached.',
            textAlign: TextAlign.center,
            style: orderDetail(13),
          ),
        ],
      ],
      trailing: IconButton(
        tooltip: 'Order support',
        icon: const Icon(Icons.headset_mic_outlined, color: _wine),
        onPressed: help,
      ),
    );
  }

  List<Widget> requestType(Store s, Json line) {
    final sku = s.sku(line['id']);
    final alternatives = s
        .owner(sku.id)
        .variants
        .where(
          (v) =>
              v.size != sku.size &&
              v.finish == sku.finish &&
              v.stock >= quantity,
        );
    if (alternatives.isEmpty) return [];
    return [
      serviceTitle('Return or exchange size'),
      serviceOptions(
        ['Return', for (final v in alternatives) 'Exchange · ${v.size}'],
        replacement == null
            ? 'Return'
            : 'Exchange · ${s.sku(replacement!).size}',
        (value) => setState(
          () => replacement = alternatives
              .where((v) => 'Exchange · ${v.size}' == value)
              .firstOrNull
              ?.id,
        ),
      ),
    ];
  }
}
