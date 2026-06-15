import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A precision vector-drawn athletic Lap Icon rendering a stadium track capsule geometry.
/// Features a horizontal straight segment extension along the bottom to shift a clean,
/// flat-backed triangular arrowhead safely into the open center area.
class StadiumTrackLapIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const StadiumTrackLapIcon({
    super.key,
    this.size = 24.0, // Standard M3 layout asset token dimension
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color iconColor = color ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StadiumTrackPainter(color: iconColor),
      ),
    );
  }
}

class _StadiumTrackPainter extends CustomPainter {
  final Color color;

  _StadiumTrackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11 // Highly legible stroke weight for poolside visibility
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final Paint fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Centered vertical and horizontal layout grids
    final double topY = h * 0.28;
    final double bottomY = h * 0.68;
    final double leftX = w * 0.26;
    final double rightX = w * 0.74;
    final double radius = (bottomY - topY) / 2;

    // --- SECTION 1: Draw the Stadium Track Framework ---
    final Path trackPath = Path();

    // 1. Start at the top-left corner straightaway
    trackPath.moveTo(leftX, topY);
    
    // 2. Flat line run to the top-right
    trackPath.lineTo(rightX, topY);

    // 3. Right cap semicircle sweeping smoothly down to 6 o'clock
    trackPath.addArc(
      Rect.fromCircle(center: Offset(rightX, topY + radius), radius: radius),
      -math.pi / 2, 
      math.pi,      
    );

    // 4. Reset pen tool matrix to execute the left cap semicircle loop
    trackPath.moveTo(leftX, bottomY);
    trackPath.addArc(
      Rect.fromCircle(center: Offset(leftX, topY + radius), radius: radius),
      math.pi / 2,  
      math.pi,      
    );

    // 5. Draw the horizontal line extension towards the right 
    // to clear the corner curve cleanly before rendering the arrowhead
    final double horizontalExtensionLength = w * 0.16;
    final double arrowAnchorX = leftX + horizontalExtensionLength;
    
    trackPath.moveTo(leftX, bottomY);
    trackPath.lineTo(arrowAnchorX, bottomY);

    // Render the updated stadium framework lines
    canvas.drawPath(trackPath, strokePaint);

    // --- SECTION 2: Draw the Flat-Backed Triangular Arrowhead ---
    final Path arrowPath = Path();
    final double arrowSize = w * 0.24; 

    // Calculate structural coordinates for a clean flat-backed triangle
    final double backEdgeX = arrowAnchorX - (arrowSize * 0.4);
    final double arrowApexX = arrowAnchorX + (arrowSize * 0.6);
    final double topPointY = bottomY - (arrowSize * 0.8);
    final double bottomPointY = bottomY + (arrowSize * 0.8);

    // Draw the triangle loop counter-clockwise
    arrowPath.moveTo(backEdgeX, topY + radius); // Midpoint transition coordinate mapping
    arrowPath.moveTo(backEdgeX, topPointY);     // 1. Top-left vertex point
    arrowPath.lineTo(backEdgeX, bottomPointY);  // 2. Straight vertical drop to bottom-left vertex
    arrowPath.lineTo(arrowApexX, bottomY);      // 3. Forward thrust to rightward apex
    arrowPath.close();

    canvas.drawPath(arrowPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _StadiumTrackPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}