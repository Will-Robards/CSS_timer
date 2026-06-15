import 'package:flutter/material.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/entities/pool_config.dart';
import '../theme/app_colors.dart';
import 'duration_text_view.dart';
import 'box_progress_container.dart';
import 'distance_swum_display.dart';

/// An isolated, Material 3 compliant telemetry tracking component.
/// 
/// Behaves as a standalone Line Replaceable Unit (LRU) inside the presentation layer.
/// It contains no knowledge of global state providers or calculation engines.
class SwimmerTelemetryCard extends StatelessWidget {
  final SwimmerState swimmer;
  final double completionProgress;
  final MeasurementUnit currentUnit;
  final bool isTimerRunning;
  final int? frozenDisplayTime;
  final int dragIndex;
  final bool isTimeFrozen;          
  final bool isLapTriggerActive;    

  // The Component Wiring Harness: Injected Action Callbacks
  final VoidCallback onResetDoubleTap;
  final VoidCallback onPlayPausePressed;
  final VoidCallback onLapPressed;

  const SwimmerTelemetryCard({
    super.key,
    required this.swimmer,
    required this.completionProgress,
    required this.currentUnit,
    required this.isTimerRunning,
    required this.onResetDoubleTap,
    required this.onPlayPausePressed,
    required this.onLapPressed,
    required this.dragIndex,
    required this.isTimeFrozen,       
    required this.isLapTriggerActive, 
    this.frozenDisplayTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderUnselected.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: Row(
          children: [
            
            // 1. SAFETY WING: Double-Tap Protected Reset
            Padding(
              padding: const EdgeInsets.only(left: 4.0, right: 6.0),
              child: Tooltip(
                message: 'Double-tap to clear',
                triggerMode: TooltipTriggerMode.tap, 
                child: GestureDetector(
                  onDoubleTap: onResetDoubleTap,
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.switchBackgroundUnselected,
                    child: Icon(Icons.refresh, size: 18, color: AppColors.criticalErrorAlert),
                  ),
                ),
              ),
            ),
            
            // 2. IDENTITY BADGE: Plain Sequence Metric
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.switchBackgroundUnselected,
              child: Text(
                '${swimmer.index + 1}', 
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.structuralText),
              ),
            ),
            const SizedBox(width: 12),
            
            // 3. MOTOR RUN CONTROLS: Left-aligned Ignition Button separates actions
            IconButton(
              icon: Icon(isTimerRunning ? Icons.pause_circle_filled : Icons.play_circle_fill),
              iconSize: 34,
              color: isTimerRunning ? Colors.orange : Colors.green,
              onPressed: onPlayPausePressed,
            ),
            const SizedBox(width: 6),

            // 4. ATHLETE PROFILE DESIGNATOR
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    swimmer.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Laps: ${swimmer.lapTimes.length}',
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedLabel),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // 5. EMBEDDED CONSOLE BLOCK: Perimeter Progress Box
            BoxProgressContainer(
              progressPercentage: completionProgress,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  
                  // 🚀 FIXED LAYOUT: Distance capsule is now FIRST, placing it on the LEFT side of the inner row
                  DistanceSwumDisplay(
                    distance: swimmer.distanceSwum,
                    unit: currentUnit,
                  ),
                  
                  const SizedBox(width: 6), // Gutter separation pass
                  
                  // 🚀 FIXED LAYOUT: Timer block container is now SECOND, placing it on the RIGHT side of the inner row
                  Container(
                    width: 72, 
                    alignment: Alignment.center,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        textTheme: Theme.of(context).textTheme.copyWith(
                          bodyMedium: TextStyle(
                            color: isTimeFrozen ? AppColors.timerFreezeText : AppColors.structuralText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      child: DurationTextView(
                        durationMs: frozenDisplayTime ?? swimmer.currentElapsedTime,         
                        borderColor: Colors.transparent, 
                        borderWidth: 0,
                      ),
                    ),
                  ),
                  
                ],
              ),
            ),
            const SizedBox(width: 12),

            // 6. HIGH-VELOCITY SPLIT TRIGGER: Isolated Right Thumb Target
            SizedBox(
              height: 44, 
              width: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: isLapTriggerActive
                      ? AppColors.coreAccentBlue 
                      : AppColors.switchBackgroundUnselected,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: isLapTriggerActive ? onLapPressed : null,
                child: StadiumTrackLapIcon(
                  size: 33,
                  color: isLapTriggerActive ? AppColors.textSelected : AppColors.mutedLabel,
                ),
              ),
            ),
            const SizedBox(width: 6),

            // 7. EXTERNAL REORDER SYSTEM CONTROL: Drag Handle Listener
            ReorderableDragStartListener(
              index: dragIndex,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 10.0),
                child: Icon(Icons.drag_handle, color: AppColors.borderUnselected),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StadiumTrackLapIcon extends StatelessWidget {
  final double size;
  final Color color;

  const StadiumTrackLapIcon({
    super.key,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StadiumTrackPainter(color: color),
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

    final double strokeWidthValue = w * 0.11;
    
    final double left = w * 0.12; 
    final double right = w * 0.88; 
    final double top = h * 0.26;
    final double bottom = h * 0.74;
    final double radius = (bottom - top) / 2;

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidthValue
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final Paint arrowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path path = Path();

    // 1. Start on the left vertical lane at the radius boundary
    path.moveTo(left, top + radius); 
    
    // 2. Trace up and around the top-left turn loop
    path.arcTo(
      Rect.fromCircle(center: Offset(left + radius, top + radius), radius: radius),
      3.14159,
      3.14159 / 2,
      false,
    );
    
    // 3. Long straight section across the top
    path.lineTo(right - radius, top);
    
    // 4. Smooth right turnaround loop
    path.arcTo(
      Rect.fromCircle(center: Offset(right - radius, top + radius), radius: radius),
      -3.14159 / 2,
      3.14159,
      false,
    );
    
    // 5. 🚀 EXTENDED RIGHT TRACK SECTION: Creeps further left to elongate the straightaway
    path.lineTo(w * 0.64, bottom);

    // 6. Complete the bottom-left curve so it rounds fully down to the bottom straightaway
    final Path leftBottomCurvePath = Path();
    leftBottomCurvePath.moveTo(left, top + radius);
    leftBottomCurvePath.arcTo(
      Rect.fromCircle(center: Offset(left + radius, top + radius), radius: radius),
      3.14159,
      -3.14159 / 2,
      false,
    );
    
    // 7. Small straight element out of the left curve
    leftBottomCurvePath.lineTo(left + radius + (w * 0.01), bottom);

    // Draw the track rails
    canvas.drawPath(path, paint);
    canvas.drawPath(leftBottomCurvePath, paint);

    // 🚀 NUDGED LEFT ARROWHEAD: Shifted slightly to the left to open up the gap
    final Path arrow = Path();
    final double arrowBaseX = left + radius + (w * 0.01); 
    final double arrowTipX = arrowBaseX + (w * 0.16); 
    final double arrowCenterY = bottom;

    arrow.moveTo(arrowTipX, arrowCenterY); 
    arrow.lineTo(arrowBaseX, arrowCenterY - (h * 0.15)); // Upper fin wing
    arrow.lineTo(arrowBaseX, arrowCenterY + (h * 0.15)); // Lower fin wing
    arrow.close();

    canvas.drawPath(arrow, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant _StadiumTrackPainter oldDelegate) => oldDelegate.color != color;
}