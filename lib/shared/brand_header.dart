import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'ui.dart';

class BrandHeader extends StatelessWidget {
  final double scale;
  final Color wordmark;
  final Color? bell;
  final Widget? leading, trailing;
  const BrandHeader(
    this.scale, {
    super.key,
    required this.wordmark,
    this.bell,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final read = s.list('read');
    final unread = s.notices.keys.any((key) => !read.contains(key));
    return SizedBox(
      height: 63 * scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: leading == null ? 19 * scale : 3 * scale,
            child:
                leading ??
                CustomPaint(
                  size: Size(39 * scale, 28 * scale),
                  painter: const _Monogram(),
                ),
          ),
          FractionallySizedBox(
            widthFactor: .425,
            child: FittedBox(
              child: Text(
                Config.brand.toUpperCase(),
                style: title.copyWith(
                  fontSize: 30,
                  letterSpacing: 6,
                  height: 1.15,
                  color: wordmark,
                  fontVariations: const [FontVariation('wght', 590)],
                ),
              ),
            ),
          ),
          Positioned(
            right: 9 * scale,
            child:
                trailing ??
                IconButton(
                  tooltip: 'Inbox',
                  onPressed: () => context.pushNamed('notifications'),
                  icon: Badge(
                    isLabelVisible: unread,
                    backgroundColor: const Color(0xffce8c19),
                    smallSize: 9 * scale,
                    child: Icon(
                      CupertinoIcons.bell,
                      color: bell ?? wordmark,
                      size: 27 * scale,
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _Monogram extends CustomPainter {
  const _Monogram();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 78);
    final paint = Paint()..color = const Color(0xffab6813);
    canvas.drawPath(
      Path()
        ..moveTo(44, 2)
        ..lineTo(47, 2)
        ..lineTo(65, 45)
        ..quadraticBezierTo(69, 54, 77, 49)
        ..quadraticBezierTo(77, 54, 57, 53)
        ..lineTo(54, 51)
        ..quadraticBezierTo(62, 51, 58, 44)
        ..lineTo(44, 10)
        ..lineTo(34, 32)
        ..cubicTo(14, 78, -11, 43, 7, 39)
        ..lineTo(7, 41)
        ..cubicTo(-6, 46, 15, 71, 32, 31)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(9, 35)
        ..quadraticBezierTo(22, 25, 57, 37),
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7,
    );
  }

  @override
  bool shouldRepaint(_Monogram oldDelegate) => false;
}
