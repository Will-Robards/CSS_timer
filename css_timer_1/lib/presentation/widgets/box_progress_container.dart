import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BoxProgressContainer extends StatelessWidget {
  final double progressPercentage;
  final Widget child;

  const BoxProgressContainer({
    super.key,
    required this.progressPercentage,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BoxProgressPainter(
        progressPercentage: progressPercentage,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: child,
      ),
    );
  }
}

class _BoxProgressPainter extends CustomPainter {
  final double progressPercentage;

  _BoxProgressPainter({
    required this.progressPercentage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double radiusValue = 8.0;
    const double strokeWidthValue = 3.0;

    
    final Paint baseTrackPaint = Paint()
      ..color = AppColors.timerProgressTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidthValue
      ..isAntiAlias = true;

  
    final Paint activeProgressPaint = Paint()
      ..color = AppColors.timerProgressSegment
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidthValue
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final Rect rect = Rect.fromLTWH(
      strokeWidthValue / 2, 
      strokeWidthValue / 2, 
      size.width - strokeWidthValue, 
      size.height - strokeWidthValue,
    );

    final RRect outerRect = RRect.fromRectAndRadius(rect, const Radius.circular(radiusValue));

    // Paint core structural light blue background rail
    canvas.drawRRect(outerRect, baseTrackPaint);

    if (progressPercentage <= 0.0) return;

    // Line-tracing vector loop (Memory-locked list fix preserved)
    final Path path = Path()..addRRect(outerRect);
    final List<ui.PathMetric> metricsList = path.computeMetrics().toList();

    if (metricsList.isNotEmpty) {
      final ui.PathMetric metric = metricsList.first;
      final double safeFactor = (progressPercentage / 100.0).clamp(0.0, 1.0);
      final double extractLength = metric.length * safeFactor;

      final Path extractPath = metric.extractPath(0.0, extractLength);
      canvas.drawPath(extractPath, activeProgressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoxProgressPainter oldDelegate) {
    return oldDelegate.progressPercentage != progressPercentage;
  }
}