import 'dart:math' as math;
import 'package:flutter/material.dart';

class LapProgressIndicator extends StatelessWidget {
  final double progressPercentage;
  final double strokeWidth;
  final Color indicatorColour;

  const LapProgressIndicator({
    super.key,
    required this.progressPercentage,
    this.strokeWidth = 4.0,
    this.indicatorColour = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(100.0),
      painter: _LapRadialPainter(
        progress: progressPercentage,
        strokeWidth: strokeWidth,
        colour: indicatorColour,
      ),
    );
  }
}

class _LapRadialPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color colour;

  // CRAFTSMAN FIX: Updated to explicit named parameters to match usage above
  const _LapRadialPainter({
    required this.progress,
    required this.strokeWidth,
    required this.colour,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = colour
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double radius = size.width / 2;
    final Offset center = Offset(radius, radius);
    
    final double sweepAngle = 2 * math.pi * (progress.clamp(0.0, 100.0) / 100.0);
    const double startAngleFromTop = -math.pi / 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngleFromTop,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _LapRadialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.colour != colour;
  }
}