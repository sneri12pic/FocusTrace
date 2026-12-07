import 'package:flutter/material.dart';

/// The real Quiet Path mark (docs/brand/quiet-path), drawn from its SVG.
class QuietPathLogo extends StatelessWidget {
  const QuietPathLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _QuietPathPainter());
}

class _QuietPathPainter extends CustomPainter {
  const _QuietPathPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 108);
    final tile = Path()
      ..moveTo(54, 0)
      ..cubicTo(94, 0, 108, 14, 108, 54)
      ..cubicTo(108, 94, 94, 108, 54, 108)
      ..cubicTo(14, 108, 0, 94, 0, 54)
      ..cubicTo(0, 14, 14, 0, 54, 0)
      ..close();
    canvas.drawPath(tile, Paint()..color = const Color(0xFF0E1520));
    canvas
      ..translate(54, 54)
      ..scale(0.128)
      ..translate(-635, -312);
    const radius = Radius.circular(45);
    final path = Path()
      ..moveTo(487, 462)
      ..lineTo(487, 428)
      ..arcToPoint(const Offset(532, 383), radius: radius)
      ..lineTo(610, 383)
      ..arcToPoint(const Offset(655, 338), radius: radius, clockwise: false)
      ..lineTo(655, 307)
      ..arcToPoint(const Offset(700, 262), radius: radius)
      ..lineTo(772, 262);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF5BC0EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 64
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      const Offset(775, 172),
      40,
      Paint()..color = const Color(0xFFA8DDF5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
