import 'package:flutter/material.dart';

class ShoppingIconPainter extends CustomPainter {
  final bool returns;
  const ShoppingIconPainter({required this.returns});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 31);
    final pen = Paint()
      ..color = const Color(0xff74000c)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.8;
    if (returns) {
      canvas.drawPath(
        Path()
          ..moveTo(16, 22)
          ..lineTo(4, 19.5)
          ..quadraticBezierTo(2.5, 19, 2.5, 17)
          ..lineTo(2.5, 6)
          ..lineTo(12.5, 2)
          ..lineTo(26, 5.5)
          ..lineTo(26, 11.5)
          ..moveTo(2.5, 6)
          ..lineTo(17.5, 9)
          ..lineTo(26, 5.5)
          ..moveTo(17.5, 9)
          ..lineTo(17.5, 13),
        pen,
      );
      pen.strokeWidth = 1.5;
      canvas.drawArc(const Rect.fromLTWH(18, 14, 12, 12), 3.5, 5.6, false, pen);
      canvas.drawPath(
        Path()
          ..moveTo(19, 16)
          ..lineTo(18, 19)
          ..lineTo(21, 19),
        pen,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(2, 11)
          ..lineTo(2, 6)
          ..quadraticBezierTo(2, 4, 4, 4)
          ..lineTo(28, 4)
          ..quadraticBezierTo(30, 4, 30, 6)
          ..lineTo(30, 11)
          ..cubicTo(26.5, 11, 26.5, 16, 30, 16)
          ..lineTo(30, 21)
          ..quadraticBezierTo(30, 23, 28, 23)
          ..lineTo(4, 23)
          ..quadraticBezierTo(2, 23, 2, 21)
          ..lineTo(2, 16)
          ..cubicTo(5.5, 16, 5.5, 11, 2, 11)
          ..close(),
        pen,
      );
      pen.strokeWidth = 1.4;
      for (double y = 6; y < 23; y += 3) {
        canvas.drawLine(Offset(9, y), Offset(9, y + .8), pen);
      }
      canvas.drawLine(const Offset(14, 18), const Offset(22, 10), pen);
      canvas.drawCircle(const Offset(15.5, 10.5), 1.4, pen);
      canvas.drawCircle(const Offset(21, 17), 1.4, pen);
    }
  }

  @override
  bool shouldRepaint(ShoppingIconPainter oldDelegate) =>
      returns != oldDelegate.returns;
}
