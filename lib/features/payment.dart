part of 'checkout.dart';

const _payWine = Color(0xff680017);
const _payCream = Color(0xfffff9f0);
const _payGold = Color(0xffbf801f);
const _blush = Color(0xfff8e2da);

TextStyle _payTitle(double size, [Color color = _payWine]) =>
    orderHeading(size, weight: 600, color: color);

Widget _paymentMark(String name, double width) => Image.asset(
  'assets/images/payment-$name.png',
  width: width,
  excludeFromSemantics: true,
);

class _PaymentHeader extends StatelessWidget {
  final double scale;
  final VoidCallback review, cart;
  const _PaymentHeader(this.scale, this.review, this.cart);

  @override
  Widget build(BuildContext context) {
    Widget line() =>
        Container(width: scale, height: 22 * scale, color: _payGold);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 13.5 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 50 * scale,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _payGold, width: .75)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 74 * scale,
                  child: IconButton(
                    tooltip: 'Back',
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.zero,
                    onPressed: review,
                    icon: Icon(
                      CupertinoIcons.chevron_back,
                      color: _payWine,
                      size: 27 * scale,
                    ),
                  ),
                ),
                line(),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 190 * scale,
                      child: FittedBox(
                        child: Text(
                          Config.brand.toUpperCase(),
                          style: title.copyWith(
                            fontSize: 30,
                            letterSpacing: 8,
                            height: 1.1,
                            color: _payWine,
                            fontVariations: const [FontVariation('wght', 560)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                line(),
                SizedBox(
                  width: 74 * scale,
                  child: IconButton(
                    tooltip: 'Shopping bag',
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.zero,
                    onPressed: cart,
                    icon: Icon(
                      CupertinoIcons.bag,
                      color: _payWine,
                      size: 30 * scale,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(minHeight: 58.5 * scale),
            padding: EdgeInsets.only(left: 3 * scale, bottom: 5 * scale),
            alignment: Alignment.centerLeft,
            child: Semantics(
              header: true,
              child: Text('Payment', style: _payTitle(36 * scale)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayBanner extends StatelessWidget {
  final double scale;
  final VoidCallback details;
  const _PayBanner(this.scale, this.details);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final count = s.lines.values.fold(0, (a, b) => a + b);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 7 * scale),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: details,
          child: Container(
            height: 130 * scale,
            padding: EdgeInsets.only(
              left: 25 * scale,
              right: 207 * scale,
              bottom: 14 * scale,
            ),
            decoration: BoxDecoration(
              color: _payWine,
              borderRadius: BorderRadius.circular(14 * scale),
              image: const DecorationImage(
                image: AssetImage('assets/images/payment-banner.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total payable',
                    style: orderHeading(
                      17 * scale,
                      weight: 510,
                      color: _payCream,
                    ),
                  ),
                  SizedBox(height: 3 * scale),
                  Text(
                    money(s.bill.total),
                    style: orderHeading(
                      43 * scale,
                      color: _payCream,
                      weight: 540,
                    ).copyWith(height: 1.05),
                  ),
                  SizedBox(height: 8 * scale),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${itemCountLabel(count)}   ·   ',
                        style: orderDetail(12.9 * scale, _payCream),
                      ),
                      Text(
                        'View details',
                        style: orderDetail(12.9 * scale, _payCream),
                      ),
                      SizedBox(width: 5 * scale),
                      Icon(
                        CupertinoIcons.chevron_down,
                        size: 14 * scale,
                        color: _payCream,
                      ),
                    ],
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

class _SelectionDot extends StatelessWidget {
  final bool selected;
  final double scale;
  const _SelectionDot(this.scale, this.selected);
  @override
  Widget build(BuildContext context) => Container(
    width: 20 * scale,
    height: 20 * scale,
    padding: EdgeInsets.all(3.2 * scale),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(width: 1.45 * scale, color: _payWine),
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: _payWine),
          )
        : null,
  );
}

const _apps = ['Google Pay', 'PhonePe', 'Paytm', 'Other UPI'];

class _UpiPanel extends StatelessWidget {
  final double scale;
  final bool selected;
  final VoidCallback choose;
  const _UpiPanel(this.scale, this.selected, this.choose);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final app = s.user['upiApp'] ?? _apps.first;
    final large = context.scale > 1.25;
    final radius = BorderRadius.circular(13 * scale);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: selected ? _payWine : orderTan,
          width: 1.25 * scale,
        ),
      ),
      child: Column(
        children: [
          Semantics(
            checked: selected,
            inMutuallyExclusiveGroup: true,
            child: InkWell(
              borderRadius: radius,
              onTap: choose,
              child: Container(
                constraints: BoxConstraints(minHeight: 49 * scale),
                padding: EdgeInsets.fromLTRB(
                  20 * scale,
                  7 * scale,
                  14.5 * scale,
                  6 * scale,
                ),
                child: Row(
                  children: [
                    _paymentMark('upi', 67 * scale),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 15.5 * scale),
                      width: scale,
                      height: 26 * scale,
                      color: _payGold,
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 17 * scale,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'UPI',
                            style: orderDetail(18 * scale, Colors.black)
                                .copyWith(
                                  fontVariations: const [
                                    FontVariation('wght', 640),
                                  ],
                                ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8 * scale,
                              vertical: 3 * scale,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffdce3ba),
                              borderRadius: BorderRadius.circular(7 * scale),
                            ),
                            child: Text(
                              'Recommended',
                              style: orderDetail(
                                11.4 * scale,
                                const Color(0xff102b14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SelectionDot(scale, selected),
                  ],
                ),
              ),
            ),
          ),
          if (selected) ...[
            Divider(
              height: .6 * scale,
              thickness: .6 * scale,
              color: const Color(0xffe2d0bd),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                16 * scale,
                13 * scale,
                2 * scale,
                15 * scale,
              ),
              child: Column(
                children: [
                  for (final group
                      in large ? [_apps.take(2), _apps.skip(2)] : [_apps])
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final name in group) ...[
                          if (name != group.first)
                            Container(
                              margin: EdgeInsets.only(top: 6 * scale),
                              height: 46 * scale,
                              width: .55 * scale,
                              color: _payGold,
                            ),
                          Expanded(
                            child: _UpiApp(scale, name, name == app, () {
                              if (!s.busy) s.update({'upiApp': name});
                            }),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UpiApp extends StatelessWidget {
  final double scale;
  final String name;
  final bool active;
  final VoidCallback choose;
  const _UpiApp(this.scale, this.name, this.active, this.choose);

  @override
  Widget build(BuildContext context) {
    final mark = switch (name) {
      'Google Pay' => _paymentMark('google', 39 * scale),
      'PhonePe' => _paymentMark('phonepe', 43 * scale),
      'Paytm' => _paymentMark('paytm', 56 * scale),
      _ => Container(
        width: 43 * scale,
        height: 42 * scale,
        decoration: BoxDecoration(
          color: const Color(0xfffaece4),
          borderRadius: BorderRadius.circular(11 * scale),
        ),
        child: Icon(CupertinoIcons.plus, color: _payWine, size: 27 * scale),
      ),
    };
    return Semantics(
      checked: active,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: choose,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 67 * scale,
                  height: 49 * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: active
                        ? Border.all(color: _payWine, width: 1.3 * scale)
                        : null,
                    borderRadius: BorderRadius.circular(12 * scale),
                  ),
                  child: mark,
                ),
                if (active)
                  Positioned(
                    top: -5.5 * scale,
                    right: -3 * scale,
                    child: Container(
                      width: 20 * scale,
                      height: 20 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _payWine,
                        border: Border.all(
                          color: _payCream,
                          width: 1.8 * scale,
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: _payCream,
                        size: 12 * scale,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 4 * scale),
            Text(
              name,
              textAlign: TextAlign.center,
              style: orderDetail(13 * scale, Colors.black).copyWith(
                height: 1.2,
                fontVariations: const [FontVariation('wght', 590)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _methods = [
  (id: 'Cards', label: 'Credit / Debit Card'),
  (id: 'Net banking', label: 'Net Banking'),
  (id: 'Wallets', label: 'Wallets'),
  (id: 'EMI', label: 'EMI'),
  (id: 'COD', label: 'Cash on Delivery'),
];

class _MethodRow extends StatelessWidget {
  final double scale;
  final ({String id, String label}) option;
  final bool selected;
  final VoidCallback choose;
  const _MethodRow(this.scale, this.option, this.selected, this.choose);

  @override
  Widget build(BuildContext context) {
    final card = option.id == 'Cards';
    final unavailable = option.id == 'COD' && !context.shop.cod;
    final rule = BorderSide(color: _payGold, width: .5 * scale);
    Widget divider() => Container(
      margin: EdgeInsets.symmetric(horizontal: 13 * scale),
      height: 14 * scale,
      width: .7 * scale,
      color: _payGold,
    );
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      hint: unavailable ? 'Unavailable above ₹5,000' : null,
      child: InkWell(
        onTap: choose,
        child: Container(
          constraints: BoxConstraints(minHeight: (card ? 64 : 53) * scale),
          decoration: BoxDecoration(
            color: selected ? _blush.withValues(alpha: .52) : null,
            border: Border(top: card ? rule : BorderSide.none, bottom: rule),
          ),
          padding: EdgeInsets.fromLTRB(
            11 * scale,
            6 * scale,
            14.5 * scale,
            6 * scale,
          ),
          child: Row(
            children: [
              Container(
                width: 52 * scale,
                height: (card ? 42 : 38.5) * scale,
                decoration: BoxDecoration(
                  color: _blush,
                  borderRadius: BorderRadius.circular(11 * scale),
                ),
                child: Center(
                  child: CustomPaint(
                    size: Size(36 * scale, 28 * scale),
                    painter: _MethodIcon(option.id),
                  ),
                ),
              ),
              SizedBox(width: (card ? 15 : 17.5) * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: orderDetail(17.3 * scale, Colors.black).copyWith(
                        fontVariations: const [FontVariation('wght', 590)],
                        height: 1.2,
                      ),
                    ),
                    if (card) ...[
                      SizedBox(height: 5 * scale),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _paymentMark('visa', 34 * scale),
                            divider(),
                            _paymentMark('mastercard', 24 * scale),
                            divider(),
                            _paymentMark('rupay', 50 * scale),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 6 * scale),
              _SelectionDot(scale, selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _PayFooter extends StatelessWidget {
  final double scale;
  final bool cod;
  final VoidCallback? pay;
  const _PayFooter(this.scale, this.cod, this.pay);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        9.5 * scale,
        20 * scale,
        9.5 * scale,
        16 * scale,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _payWine,
              foregroundColor: _payCream,
              disabledBackgroundColor: const Color(0xff8e6e72),
              minimumSize: Size(0, 47.5 * scale),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.symmetric(
                vertical: 6 * scale,
                horizontal: 8 * scale,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13 * scale),
              ),
            ),
            onPressed: pay,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.lock, color: _payCream, size: 29 * scale),
                SizedBox(width: 10 * scale),
                Flexible(
                  child: Text(
                    s.busy
                        ? 'Processing…'
                        : cod
                        ? 'Place COD order'
                        : 'Pay ${money(s.bill.total)}',
                    style: _payTitle(23 * scale, _payCream),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(width: 9 * scale),
                Icon(
                  CupertinoIcons.arrow_right,
                  color: _payCream,
                  size: 21 * scale,
                ),
              ],
            ),
          ),
          SizedBox(height: 4 * scale),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.checkmark_shield,
                size: 24 * scale,
                color: _payWine,
              ),
              SizedBox(width: 7 * scale),
              Flexible(
                child: Text(
                  'Secure payment',
                  style: orderDetail(14 * scale, Colors.black),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MethodIcon extends CustomPainter {
  final String id;
  const _MethodIcon(this.id);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36);
    final pen = Paint()
      ..color = _payWine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void box(double x, double y, double w, double h) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(3),
      ),
      pen,
    );
    void line(double x, double y, double u, double v) =>
        canvas.drawLine(Offset(x, y), Offset(u, v), pen);
    void dot(double x, double y) => canvas.drawCircle(Offset(x, y), .35, pen);
    switch (id) {
      case 'Cards':
        box(4, 4, 28, 20);
        line(4, 10, 32, 10);
        line(24, 19, 28, 19);
      case 'Net banking':
        canvas.drawPath(
          Path()
            ..moveTo(6, 10)
            ..lineTo(18, 1.5)
            ..lineTo(30, 10)
            ..close(),
          pen,
        );
        dot(18, 6.5);
        for (final x in [9.0, 15.0, 21.0, 27.0]) {
          line(x, 13, x, 21);
        }
        line(6, 25, 30, 25);
      case 'Wallets':
        box(6, 7, 25, 18);
        canvas.drawPath(
          Path()
            ..moveTo(11, 7)
            ..lineTo(24, 2.5)
            ..quadraticBezierTo(26, 1.5, 27.5, 7),
          pen,
        );
        canvas.drawPath(
          Path()
            ..moveTo(31, 18)
            ..lineTo(24, 18)
            ..cubicTo(21, 18, 21, 13, 24, 14),
          pen,
        );
      case 'EMI':
        box(6, 5, 24, 21);
        line(6, 11, 30, 11);
        line(12, 2, 12, 7);
        line(24, 2, 24, 7);
        for (final x in [13.0, 18.0, 23.0]) {
          dot(x, 15.5);
          dot(x, 20.5);
        }
      case 'COD':
        box(2, 4.5, 32, 19);
        pen.strokeWidth = 1.4;
        canvas.drawPath(
          Path()
            ..moveTo(5, 10)
            ..quadraticBezierTo(9, 10, 9, 6)
            ..lineTo(27, 6)
            ..quadraticBezierTo(27, 10, 31, 10)
            ..lineTo(31, 18)
            ..quadraticBezierTo(27, 18, 27, 22)
            ..lineTo(9, 22)
            ..quadraticBezierTo(9, 18, 5, 18)
            ..close(),
          pen,
        );
        line(15, 10, 21, 10);
        line(15, 13, 21, 13);
        canvas.drawPath(
          Path()
            ..moveTo(17, 10)
            ..cubicTo(21, 10, 21, 16, 15, 16)
            ..lineTo(19, 20),
          pen,
        );
    }
  }

  @override
  bool shouldRepaint(_MethodIcon oldDelegate) => id != oldDelegate.id;
}
