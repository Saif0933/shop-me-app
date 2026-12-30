import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'shopping_icon.dart';
import 'ui.dart';

const orderWine = Color(0xff600510);
const orderCream = Color(0xfffff6ed);
const orderTan = Color(0xffd4a681);
const _brown = Color(0xff594544);

TextStyle orderHeading(
  double size, {
  double weight = 700,
  Color color = orderWine,
}) => title.copyWith(
  fontSize: size,
  fontFamilyFallback: const ['Inter'],
  fontVariations: [FontVariation('wght', weight)],
  letterSpacing: -size * .01,
  height: 1.2,
  color: color,
);

TextStyle orderDetail(double size, [Color color = _brown]) => TextStyle(
  fontSize: size,
  fontVariations: const [FontVariation('wght', 450)],
  letterSpacing: -size * .025,
  height: 1.3,
  color: color,
);

String itemCountLabel(int count) => count == 1 ? '1 item' : '$count items';

String? maskedAddressPhone(Json address) {
  final phone = normalize(address['Mobile'] ?? '');
  return phone == null
      ? null
      : '${Config.prefix} •••••• ${phone.substring(phone.length - 4)}';
}

class OrderPhoto extends StatelessWidget {
  final int image;
  final String name;
  const OrderPhoto(this.image, this.name, {super.key});

  @override
  Widget build(BuildContext context) => image == 25 || image == 26
      ? FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: 810,
            height: image == 26 ? 580 : 637,
            child: ArrivalPhoto(image - 20),
          ),
        )
      : FittedBox(fit: BoxFit.cover, child: Photo(image, name, size: 180));
}

class OrderItemRow extends StatelessWidget {
  final String name, options;
  final int image, qty, unitPrice;
  final double scale;
  final Size photoSize;
  const OrderItemRow({
    required this.name,
    required this.options,
    required this.image,
    required this.qty,
    required this.unitPrice,
    required this.scale,
    this.photoSize = const Size(101, 86),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final price = Text(money(unitPrice * qty), style: orderHeading(20 * scale));
    final stacked = context.scale > 1.25;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11 * scale),
          child: SizedBox(
            width: photoSize.width * scale,
            height: photoSize.height * scale,
            child: OrderPhoto(image, name),
          ),
        ),
        SizedBox(width: 13 * scale),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 13 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(name, style: orderHeading(17 * scale)),
                    ),
                    if (!stacked) ...[SizedBox(width: 5 * scale), price],
                  ],
                ),
                SizedBox(height: 3 * scale),
                Text(
                  '$options   •   Qty $qty',
                  style: orderDetail(12.5 * scale),
                ),
                if (stacked) price,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CouponTile extends StatelessWidget {
  final double scale;
  final bool checkout;
  const CouponTile(this.scale, {this.checkout = false, super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final coupon = checkout ? s.code : s.user['coupon'] ?? '';
    return CustomPaint(
      painter: _CouponBorder(scale),
      child: InkWell(
        onTap: () => context.push(checkout ? '/offers' : '/offers?bag=true'),
        borderRadius: BorderRadius.circular(11 * scale),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: (checkout ? 15 : 17) * scale,
            vertical: (checkout ? 4 : 7) * scale,
          ),
          constraints: BoxConstraints(
            minHeight: (checkout ? 35.5 : 44.5) * scale,
          ),
          child: Row(
            children: [
              CustomPaint(
                size: const Size(32, 30) * (checkout ? .9 : 1) * scale,
                painter: const ShoppingIconPainter(returns: false),
              ),
              SizedBox(width: (checkout ? 11 : 14) * scale),
              Expanded(
                child: Text(
                  coupon == ''
                      ? (checkout ? 'Apply coupon' : 'Apply Coupon')
                      : 'Coupon · $coupon',
                  style: orderHeading((checkout ? 16 : 18) * scale),
                ),
              ),
              Icon(
                CupertinoIcons.arrow_right,
                color: orderWine,
                size: 22 * scale,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PriceDetails extends StatelessWidget {
  final double scale;
  final bool checkout;
  const PriceDetails(this.scale, {this.checkout = false, super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final bill = checkout ? s.bill : s.bagBill;
    Widget line(
      String label,
      String amount, {
      bool free = false,
      bool total = false,
    }) => Padding(
      padding: EdgeInsets.symmetric(horizontal: (total ? 2 : 4) * scale),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6 * scale,
        children: [
          Text(
            label,
            style: total
                ? orderHeading((checkout ? 22.5 : 23.5) * scale)
                : orderDetail((checkout ? 14.5 : 15.5) * scale),
          ),
          Text(
            amount,
            style: total
                ? orderHeading((checkout ? 25.5 : 26) * scale)
                : orderDetail(
                    (checkout ? 14.5 : 15.5) * scale,
                    free ? const Color(0xff347212) : const Color(0xff380308),
                  ).copyWith(
                    fontVariations: const [FontVariation('wght', 630)],
                  ),
          ),
        ],
      ),
    );
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 2 * scale),
            child: Text(
              checkout ? 'Price details' : 'Price Details',
              style: orderHeading((checkout ? 24 : 25.5) * scale),
            ),
          ),
          SizedBox(height: (checkout ? 4 : 10) * scale),
          line(
            checkout ? 'Subtotal' : 'Subtotal (${itemCountLabel(s.count)})',
            money(bill.items),
          ),
          if (bill.savings > 0) line('Coupon savings', money(-bill.savings)),
          SizedBox(height: (checkout ? 4 : 7) * scale),
          line(
            'Delivery',
            bill.shipping == 0 ? 'FREE' : money(bill.shipping),
            free: bill.shipping == 0,
          ),
          if (bill.fees != 0) line('Fees', money(bill.fees)),
          if (bill.tax != 0) line('Extra tax', money(bill.tax)),
          Divider(
            height: (checkout ? 17 : 23) * scale,
            thickness: .8 * scale,
            color: orderTan,
          ),
          line(
            checkout ? 'Total amount' : 'Total Amount',
            money(bill.total),
            total: true,
          ),
          Padding(
            padding: EdgeInsets.only(left: 4 * scale, top: 2 * scale),
            child: Text(
              'Inclusive of all taxes',
              style: orderDetail((checkout ? 12.5 : 13) * scale),
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponBorder extends CustomPainter {
  final double scale;
  const _CouponBorder(this.scale);

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(11 * scale),
        ),
      );
    final pen = Paint()
      ..color = const Color(0xffb26b10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9 * scale;
    final edge = border.computeMetrics().first;
    for (double d = 0; d < edge.length; d += 7 * scale) {
      canvas.drawPath(edge.extractPath(d, d + 4.5 * scale), pen);
    }
  }

  @override
  bool shouldRepaint(_CouponBorder oldDelegate) => scale != oldDelegate.scale;
}
