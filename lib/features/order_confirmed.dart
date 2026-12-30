part of 'checkout.dart';

class _OrderConfirmed extends StatelessWidget {
  final Json order;
  const _OrderConfirmed(this.order);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final id = order['id'];
    void home() => context.go('/home');
    return Scaffold(
      backgroundColor: _payCream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                final compact = bounds.maxHeight < 850 * scale;
                Widget gap(double n) => SizedBox(height: n * scale);
                final shape = RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14 * scale),
                );
                final buttonSize = Size(0, (52 * scale).clamp(48, 70));
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: (20 * scale - top).clamp(0, 32),
                    bottom: 18 * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandHeader(
                        scale,
                        wordmark: _payWine,
                        leading: IconButton(
                          tooltip: 'Close',
                          onPressed: home,
                          icon: Icon(
                            CupertinoIcons.xmark,
                            size: 21 * scale,
                            color: _payWine,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Order support',
                          onPressed: () => context.push('/help?order=$id'),
                          icon: Icon(
                            Icons.headset_mic_outlined,
                            size: 25 * scale,
                            color: _payWine,
                          ),
                        ),
                      ),
                      _Celebration(scale),
                      gap(compact ? 10 : 15),
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          'Order confirmed',
                          textAlign: TextAlign.center,
                          style: _payTitle(32 * scale),
                        ),
                      ),
                      gap(5),
                      Text(
                        'Thank you for shopping with us.',
                        textAlign: TextAlign.center,
                        style: orderDetail(15.5 * scale),
                      ),
                      gap(compact ? 16 : 25),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _OrderReceipt(order, scale),
                            gap(compact ? 16 : 24),
                            FilledButton.icon(
                              onPressed: () => context.go('/orders/$id'),
                              style: FilledButton.styleFrom(
                                backgroundColor: _payWine,
                                foregroundColor: _payCream,
                                shape: shape,
                                minimumSize: buttonSize,
                              ),
                              iconAlignment: IconAlignment.end,
                              icon: Icon(
                                CupertinoIcons.arrow_right,
                                size: 22 * scale,
                              ),
                              label: Text(
                                'View order',
                                textAlign: TextAlign.center,
                                style: _payTitle(19 * scale, _payCream),
                              ),
                            ),
                            gap(14),
                            OutlinedButton.icon(
                              onPressed: home,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _payWine,
                                shape: shape,
                                minimumSize: buttonSize,
                                side: BorderSide(
                                  color: _payWine,
                                  width: 1.1 * scale,
                                ),
                              ),
                              icon: Icon(CupertinoIcons.bag, size: 22 * scale),
                              label: Text(
                                'Continue shopping',
                                textAlign: TextAlign.center,
                                style: _payTitle(18 * scale),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Celebration extends StatelessWidget {
  final double scale;
  const _Celebration(this.scale);

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      Padding(
        padding: EdgeInsets.only(bottom: 22 * scale),
        child: Container(
          height: 181 * scale,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/order-confirmed.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          foregroundDecoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _payCream,
                Color(0x00fff9f0),
                Color(0x00fff9f0),
                _payCream,
              ],
              stops: [0, .11, .85, 1],
            ),
          ),
        ),
      ),
      TweenAnimationBuilder<double>(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 460),
        tween: Tween(begin: .6, end: 1),
        curve: Curves.easeOutBack,
        builder: (_, value, child) =>
            Transform.scale(scale: value, child: child),
        child: Container(
          width: 55 * scale,
          height: 55 * scale,
          decoration: BoxDecoration(
            color: const Color(0xff286341),
            shape: BoxShape.circle,
            border: Border.all(color: _payCream, width: 4 * scale),
            boxShadow: const [
              BoxShadow(
                color: Color(0x224b2815),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.check_rounded,
            size: 32 * scale,
            color: Colors.white,
          ),
        ),
      ),
    ],
  );
}

class _OrderReceipt extends StatelessWidget {
  final Json order;
  final double scale;
  const _OrderReceipt(this.order, this.scale);

  @override
  Widget build(BuildContext context) {
    final String id = order['id'];
    final lines = List<Json>.from(order['lines']);
    final count = lines.fold<int>(0, (n, line) => n + (line['qty'] as int));
    final Json address = order['address'];
    String addressLine(List<String> keys) => keys
        .map((key) => address[key])
        .whereType<String>()
        .where((part) => part.trim().isNotEmpty)
        .join(', ');
    final street = addressLine(['House and street', 'Locality', 'Landmark']);
    final city = addressLine(['City', 'State']);
    final date = DateTime.fromMillisecondsSinceEpoch(order['time']);
    final paid = order['payment'] == 'Paid';
    final method = switch (order['method']) {
      'UPI' => order['upiApp'] ?? 'UPI',
      'Cards' => 'Card',
      'COD' => 'Cash on delivery',
      _ => order['method'],
    };
    Widget gap(double n) => SizedBox(height: n * scale);
    Widget info(
      IconData icon,
      String label,
      String value, {
      bool tracking = false,
    }) => Row(
      children: [
        Container(
          width: 43 * scale,
          height: 43 * scale,
          decoration: BoxDecoration(
            color: _blush,
            borderRadius: BorderRadius.circular(13 * scale),
          ),
          child: Icon(icon, color: _payWine, size: 24 * scale),
        ),
        SizedBox(width: 13 * scale),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: orderHeading(17.5 * scale, weight: 600)),
              gap(5),
              Text(
                value,
                style: orderDetail(
                  15 * scale,
                  tracking ? green : const Color(0xff594544),
                ),
              ),
              if (tracking && context.scale > 1.25)
                Padding(
                  padding: EdgeInsets.only(top: 5 * scale),
                  child: Text(
                    'Track order',
                    style: orderDetail(14 * scale, _payWine),
                  ),
                ),
            ],
          ),
        ),
        if (tracking && context.scale <= 1.25) ...[
          Text(
            'Track order',
            style: orderDetail(
              14 * scale,
              _payWine,
            ).copyWith(fontVariations: const [FontVariation('wght', 600)]),
          ),
          SizedBox(width: 4 * scale),
          Icon(
            CupertinoIcons.chevron_forward,
            color: _payWine,
            size: 16 * scale,
          ),
        ],
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xfffffcf7),
        borderRadius: BorderRadius.circular(19 * scale),
        border: Border.all(color: const Color(0xffdfb894), width: .9 * scale),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0c6c390f),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 19, 17, 20) * scale,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Tooltip(
                        message: 'Copy order ID',
                        child: InkWell(
                          onTap: () async {
                            await Clipboard.setData(ClipboardData(text: id));
                            if (context.mounted) context.say('Order ID copied');
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Order #$id',
                                      style: _payTitle(21 * scale),
                                    ),
                                  ),
                                  SizedBox(width: 7 * scale),
                                  Icon(
                                    Icons.copy_rounded,
                                    size: 16 * scale,
                                    color: _payWine,
                                  ),
                                ],
                              ),
                              gap(4),
                              Text(
                                "${day(order['time'])}   ·   ${itemCountLabel(count)}",
                                style: orderDetail(14 * scale),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (context.scale <= 1.4)
                      for (final line in lines.take(2)) ...[
                        SizedBox(width: 7 * scale),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10 * scale),
                          child: SizedBox.square(
                            dimension: 54 * scale,
                            child: OrderPhoto(line['image'], line['name']),
                          ),
                        ),
                      ],
                  ],
                ),
                Divider(
                  height: 37 * scale,
                  thickness: .7 * scale,
                  color: const Color(0xffe7cfb4),
                ),
                InkWell(
                  onTap: () => context.push('/orders/$id/track'),
                  child: info(
                    Icons.local_shipping_outlined,
                    'Estimated delivery',
                    deliveryWindow(date),
                    tracking: true,
                  ),
                ),
                gap(20),
                info(
                  CupertinoIcons.location_solid,
                  "Deliver to ${address['Recipient']}",
                  "$street\n$city ${address['PIN']}",
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 17) *
                scale,
            decoration: const BoxDecoration(
              color: Color(0xfffbeae2),
              border: Border(
                top: BorderSide(color: Color(0xffe7cfb4), width: .8),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order total', style: _payTitle(18 * scale)),
                    gap(3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5 * scale,
                      children: [
                        Icon(
                          paid
                              ? Icons.check_circle_outline_rounded
                              : CupertinoIcons.clock,
                          size: 16 * scale,
                          color: paid ? green : _payWine,
                        ),
                        Text(
                          order['payment'],
                          style: orderDetail(
                            13.5 * scale,
                            paid ? green : _payWine,
                          ),
                        ),
                        if (paid)
                          Text('·  $method', style: orderDetail(13.5 * scale)),
                      ],
                    ),
                  ],
                ),
                Text(
                  money(order['bill']['Total']),
                  style: _payTitle(25 * scale),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
