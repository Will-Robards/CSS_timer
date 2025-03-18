import 'package:flutter/material.dart';

class RadialWidget extends StatelessWidget {
  final double progress;
  final double strokeWidth;
  final Color color;

  const RadialWidget({
    super.key, // Convert 'key' to a super parameter
    required this.progress,
    this.strokeWidth = 4.0,
    this.color = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(100.0),
      painter: _RadialPainter(progress, strokeWidth, color),
    );
  }
}

class _RadialPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;

  _RadialPainter(this.progress, this.strokeWidth, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double radius = size.width / 2;
    final Offset center = Offset(radius, radius);
    final double angle = 2 * 3.141592653589793 * (progress / 100);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.141592653589793 / 2,
      angle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
