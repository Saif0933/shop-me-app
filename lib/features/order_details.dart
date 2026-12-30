part of 'orders.dart';

class OrderView extends StatelessWidget {
  final Json order;
  const OrderView(this.order, {super.key});

  @override
  Widget build(BuildContext context) => _ReturnWindow(order, _details);

  Widget _details(BuildContext context) {
    final s = context.shop;
    final lines = List<Json>.from(order['lines']);
    final id = order['id'];
    final delivered = order['status'] == 'Delivered';
    final split = lines.any((l) => s.lineStatus(order, l) != order['status']);
    final count = lines.fold<int>(0, (sum, item) => sum + (item['qty'] as int));
    final requests = s.rows('requests').where((r) => r['order'] == id);
    final top = MediaQuery.paddingOf(context).top;
    final scale = context.width.clamp(0, 540).toDouble() / 426;
    void help() => context.push('/help?order=$id');
    Widget gap(double n) => SizedBox(height: n * scale);
    Widget inset(Widget child, [double n = 16]) => Padding(
      padding: EdgeInsets.symmetric(horizontal: n * scale),
      child: child,
    );
    bool eligible(String kind) =>
        lines.any((line) => s.eligible(order, line, kind));
    final cancel = eligible('cancel');
    final returns = eligible('return');
    final review = eligible('review');

    return Scaffold(
      backgroundColor: orderCream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: (25 * scale - top).clamp(0, 32),
                bottom: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BrandHeader(
                    scale,
                    wordmark: _wine,
                    leading: IconButton(
                      tooltip: 'Back',
                      onPressed: context.back,
                      icon: Icon(
                        CupertinoIcons.chevron_back,
                        size: 27 * scale,
                        color: _wine,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Order support',
                      onPressed: help,
                      icon: Icon(
                        Icons.headset_mic_outlined,
                        size: 27 * scale,
                        color: _wine,
                      ),
                    ),
                  ),
                  inset(
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Order Details',
                            style: orderHeading(32 * scale, color: _wine),
                          ),
                        ),
                        Tooltip(
                          message: 'Copy order ID',
                          child: InkWell(
                            onTap: () async {
                              await Clipboard.setData(ClipboardData(text: id));
                              if (context.mounted) {
                                context.say('Order ID copied');
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 12 * scale,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '#$id',
                                    style: orderDetail(14 * scale, _wine),
                                  ),
                                  SizedBox(width: 6 * scale),
                                  Icon(
                                    Icons.copy_rounded,
                                    color: _wine,
                                    size: 16 * scale,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  gap(13),
                  if (delivered)
                    inset(_DeliveryBanner(order, scale), 12)
                  else
                    inset(_OrderProgress(order, scale), 12),
                  gap(19),
                  inset(
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Order summary ($count)',
                          style: orderHeading(21 * scale, color: _wine),
                        ),
                        Text(
                          "Placed ${day(order['time'])}",
                          style: orderDetail(13 * scale),
                        ),
                      ],
                    ),
                  ),
                  gap(13),
                  for (final (index, line) in lines.indexed) ...[
                    if (index > 0)
                      inset(
                        Divider(
                          height: 25 * scale,
                          color: orderTan,
                          thickness: .6,
                        ),
                      ),
                    inset(_PurchasedItem(order, line, scale, showStage: split)),
                  ],
                  if (returns || review) ...[
                    gap(16),
                    inset(
                      _DeliveryActions(
                        scale,
                        order,
                        review: review,
                        returns: returns,
                      ),
                      12,
                    ),
                  ],
                  for (final request in requests)
                    inset(
                      nav(
                        context,
                        "${request['kind']} · ${request['id']}",
                        "/requests/${request['id']}",
                        CupertinoIcons.arrow_uturn_left,
                      ),
                    ),
                  gap(17),
                  inset(_Receipt(order, scale), 12),
                  gap(19),
                  inset(_Destination(order, scale)),
                  if (cancel) ...[
                    gap(18),
                    inset(
                      OutlinedButton.icon(
                        onPressed: () => context.push('/orders/$id/cancel'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: orderTan),
                          foregroundColor: _wine,
                          minimumSize: const Size(0, 48),
                        ),
                        icon: Icon(
                          CupertinoIcons.xmark_circle,
                          size: 20 * scale,
                        ),
                        label: Text(
                          'Cancel items',
                          style: orderHeading(
                            16 * scale,
                            color: _wine,
                            weight: 600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  gap(13),
                  inset(
                    const Divider(color: orderTan, thickness: .6, height: 1),
                  ),
                  inset(
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.headset_mic_outlined,
                        color: _wine,
                      ),
                      title: Text(
                        'Get help',
                        style: orderHeading(17 * scale, color: _wine),
                      ),
                      trailing: const Icon(
                        CupertinoIcons.arrow_right,
                        color: _wine,
                      ),
                      onTap: help,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryBanner extends StatelessWidget {
  final Json order;
  final double scale;
  const _DeliveryBanner(this.order, this.scale);

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xffffdfa3);
    final delivered = order['delivered'];
    final large = context.scale > 1.22;
    return Material(
      borderRadius: BorderRadius.circular(16 * scale),
      color: orderWine,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/order-delivered.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            opacity: large ? .27 : 1,
          ),
        ),
        child: InkWell(
          onTap: () => context.push("/orders/${order['id']}/track"),
          child: Container(
            constraints: BoxConstraints(minHeight: 126 * scale),
            padding: EdgeInsets.fromLTRB(19, 13, large ? 14 : 138, 12) * scale,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: gold,
                      size: 28 * scale,
                    ),
                    SizedBox(width: 9 * scale),
                    Flexible(
                      child: Text(
                        'Delivered',
                        style: orderHeading(27 * scale, color: orderCream),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5 * scale),
                if (delivered != null)
                  Text(
                    DateFormat(
                      'EEEE, d MMMM y',
                      Config.locale,
                    ).format(DateTime.fromMillisecondsSinceEpoch(delivered)),
                    style: orderDetail(14 * scale, orderCream),
                  ),
                SizedBox(height: 14 * scale),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Track order',
                        style: orderHeading(
                          15 * scale,
                          color: gold,
                          weight: 600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Icon(
                      CupertinoIcons.arrow_right,
                      size: 18 * scale,
                      color: gold,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PurchasedItem extends StatelessWidget {
  final Json order, line;
  final double scale;
  final bool showStage;
  const _PurchasedItem(
    this.order,
    this.line,
    this.scale, {
    required this.showStage,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final sku = s.sku(line['id']);
    final status = s.lineStatus(order, line);
    final price = Text(
      money(line['price'] * line['qty']),
      style: orderHeading(19 * scale, color: _wine),
    );
    final stacked = context.scale > 1.25;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                line['name'],
                style: orderHeading(17.5 * scale, color: orderWine),
              ),
            ),
            if (!stacked) ...[SizedBox(width: 6 * scale), price],
          ],
        ),
        SizedBox(height: 4 * scale),
        Text(
          "${line['options']}   •   Qty ${line['qty']}",
          style: orderDetail(13 * scale),
        ),
        if (stacked) price,
        if (showStage &&
            (status != 'Delivered' || order['status'] != 'Delivered'))
          Text(status, style: orderDetail(13 * scale, _wine)),
        if (!line['returnable'] && status != 'Cancelled')
          Text(
            'Final sale · Not eligible for return',
            style: orderDetail(12 * scale),
          ),
        if (line['used'] > 0)
          Text("${line['used']} in requests", style: orderDetail(12 * scale)),
        SizedBox(height: 3 * scale),
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () => _reorder(context, sku.id),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8 * scale),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.bag_badge_plus,
                    size: 19 * scale,
                    color: _wine,
                  ),
                  SizedBox(width: 7 * scale),
                  Flexible(
                    child: Text(
                      sku.price == line['price']
                          ? 'Buy again'
                          : 'Buy again at ${money(sku.price)}',
                      style: orderHeading(
                        14.5 * scale,
                        color: _wine,
                        weight: 600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12 * scale),
          child: SizedBox(
            width: 104 * scale,
            height: 96 * scale,
            child: OrderPhoto(line['image'], line['name']),
          ),
        ),
        SizedBox(width: 14 * scale),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 4 * scale),
            child: details,
          ),
        ),
      ],
    );
  }
}

class _DeliveryActions extends StatelessWidget {
  final double scale;
  final Json order;
  final bool review, returns;
  const _DeliveryActions(
    this.scale,
    this.order, {
    required this.review,
    required this.returns,
  });

  @override
  Widget build(BuildContext context) {
    final buttons = [
      if (returns)
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: EdgeInsets.symmetric(
              horizontal: 6 * scale,
              vertical: 9 * scale,
            ),
            side: BorderSide(color: _wine, width: scale),
            foregroundColor: _wine,
          ),
          onPressed: () => context.push("/orders/${order['id']}/return"),
          icon: Icon(CupertinoIcons.arrow_2_squarepath, size: 20 * scale),
          label: Text(
            'Return or exchange',
            textAlign: TextAlign.center,
            style: orderHeading(15 * scale, color: _wine, weight: 600),
          ),
        ),
      if (review)
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: EdgeInsets.symmetric(
              horizontal: 6 * scale,
              vertical: 9 * scale,
            ),
            backgroundColor: _wine,
            foregroundColor: orderCream,
          ),
          onPressed: () => showOrderReview(context, order),
          icon: Icon(CupertinoIcons.star, size: 20 * scale),
          label: Text(
            'Write a review',
            textAlign: TextAlign.center,
            style: orderHeading(15 * scale, color: orderCream, weight: 600),
          ),
        ),
    ];
    if (context.scale > 1.1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10 * scale,
        children: buttons,
      );
    }
    return Row(
      spacing: 10 * scale,
      children: [
        for (final (i, button) in buttons.indexed)
          Expanded(flex: i == 0 ? 55 : 45, child: button),
      ],
    );
  }
}

class _Receipt extends StatelessWidget {
  final Json order;
  final double scale;
  const _Receipt(this.order, this.scale);

  @override
  Widget build(BuildContext context) {
    final Json bill = order['bill'];
    final paid = order['payment'] == 'Paid';
    final cancelled = order['status'] == 'Cancelled';
    final payment = cancelled && !paid ? 'Cancelled' : order['payment'];
    Widget row(String label, String amount, {bool total = false}) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8 * scale,
      children: [
        Text(
          label,
          style: total
              ? orderHeading(19 * scale, color: _wine)
              : orderDetail(14 * scale),
        ),
        Text(
          amount,
          style: total
              ? orderHeading(21 * scale, color: _wine)
              : orderDetail(
                  14 * scale,
                  amount == 'FREE' ? green : ink,
                ).copyWith(fontVariations: const [FontVariation('wght', 600)]),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 15 * scale,
        vertical: 13 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0xfffff0e7),
        borderRadius: BorderRadius.circular(15 * scale),
        border: Border.all(color: const Color(0xffeac7ab)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                'Payment summary',
                style: orderHeading(20 * scale, color: _wine),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: 5 * scale,
                  horizontal: 10 * scale,
                ),
                decoration: BoxDecoration(
                  color: paid
                      ? const Color(0xffe6ecd9)
                      : const Color(0xfff7dfce),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$payment  ·  ${order['method']}",
                  style: orderDetail(
                    12 * scale,
                    paid ? const Color(0xff30591e) : orderWine,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * scale),
          row('Subtotal', money(bill['Items'])),
          for (final entry in bill.entries)
            if (entry.key != 'Items' &&
                entry.key != 'Total' &&
                (entry.value != 0 || entry.key == 'Shipping')) ...[
              SizedBox(height: 5 * scale),
              row(
                entry.key == 'Shipping' ? 'Delivery' : entry.key,
                entry.value == 0 ? 'FREE' : money(entry.value),
              ),
            ],
          Divider(height: 18 * scale, color: orderTan, thickness: .6),
          row(
            paid ? 'Total paid' : 'Order total',
            money(bill['Total']),
            total: true,
          ),
          Text('GST included in item prices', style: orderDetail(12 * scale)),
        ],
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  final Json order;
  final double scale;
  const _Destination(this.order, this.scale);

  @override
  Widget build(BuildContext context) {
    final Json address = order['address'];
    final phone = maskedAddressPhone(address);
    final street = ['House and street', 'Locality', 'Landmark', 'City', 'State']
        .map((field) => address[field])
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .join(', ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 19 * scale,
          backgroundColor: const Color(0xfff9ded5),
          child: Icon(
            Icons.location_on_outlined,
            color: _wine,
            size: 23 * scale,
          ),
        ),
        SizedBox(width: 12 * scale),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delivery address',
                style: orderHeading(19 * scale, color: _wine),
              ),
              SizedBox(height: 5 * scale),
              Text(
                "${address['Recipient']}  ·  ${address['Type']}",
                style: orderDetail(
                  14 * scale,
                  ink,
                ).copyWith(fontVariations: const [FontVariation('wght', 600)]),
              ),
              SizedBox(height: 3 * scale),
              Text("$street ${address['PIN']}", style: orderDetail(14 * scale)),
              if (phone != null) Text(phone, style: orderDetail(14 * scale)),
              if ((order['gift'] ?? '') != '') ...[
                SizedBox(height: 8 * scale),
                Text("Gift · ${order['gift']}", style: orderDetail(14 * scale)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
