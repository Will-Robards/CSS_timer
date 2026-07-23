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
      // Ultra-dense vertical margins to handle multi-swimmer lanes simultaneously
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderUnselected.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- TOP HEADER LAYER: HARD-LEFT SWIMMER NAME ---
            Padding(
              padding: const EdgeInsets.only(left: 2.0, bottom: 6.0),
              child: Text(
                swimmer.name,
                style: const TextStyle(
                  fontSize: 14, 
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.1,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),

            // --- BOTTOM CONTROL & TELEMETRY DECK ---
            Row(
              children: [
                // 1. LEFT FLANK: HARDWARE CONTROLS (Drag, Reset, Start/Pause)
                ReorderableDragStartListener(
                  index: dragIndex,
                  child: const Padding(
                    padding: EdgeInsets.only(left: 0.0, right: 6.0),
                    child: Icon(Icons.drag_handle, color: AppColors.borderUnselected, size: 20),
                  ),
                ),
                
                GestureDetector(
                  onDoubleTap: onResetDoubleTap,
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.switchBackgroundUnselected,
                    child: Icon(Icons.refresh, size: 14, color: AppColors.criticalErrorAlert),
                  ),
                ),
                const SizedBox(width: 6),

                IconButton(
                  icon: Icon(isTimerRunning ? Icons.pause_circle_filled : Icons.play_circle_fill),
                  iconSize: 34,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  color: isTimerRunning ? Colors.orange : Colors.green,
                  onPressed: onPlayPausePressed,
                ),
                const SizedBox(width: 10),
                
                // --- CENTER TELEMETRY TRACK: FULL PRECISION TIMING BOX WITH COMPACT DELIMITER ---
                Expanded(
                  child: BoxProgressContainer(
                    progressPercentage: completionProgress,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Threshold: Hide distance badge on ultra-narrow containers (< 130px)
                          final bool isUltraCompact = constraints.maxWidth < 130;

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 1. Lengths Swum (e.g., 16)
                              Text(
                                '${swimmer.lapTimes.length * 2}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isTimeFrozen ? AppColors.timerFreezeText : AppColors.structuralText,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              
                              // 2. Adaptive Delimiter / Distance Display
                              if (isUltraCompact) ...[
                                // When 400m is dropped, insert a crisp delimiter to separate Laps from Minutes!
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3.0),
                                  child: Text(
                                    ':',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isTimeFrozen ? AppColors.timerFreezeText : AppColors.structuralText,
                                    ),
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(width: 6),
                                // Standard distance badge (e.g., 400m)
                                DistanceSwumDisplay(
                                  distance: swimmer.distanceSwum,
                                  unit: currentUnit,
                                ),
                                const SizedBox(width: 6),
                              ],

                              // 3. Duration Display - FittedBox guarantees single-line scaling
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.center,
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      textTheme: Theme.of(context).textTheme.copyWith(
                                        bodyMedium: TextStyle(
                                          color: isTimeFrozen ? AppColors.timerFreezeText : AppColors.structuralText,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          fontFeatures: const [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ),
                                    child: DurationTextView(
                                      durationMs: frozenDisplayTime ?? swimmer.currentElapsedTime,
                                      showMilliseconds: true,
                                      borderColor: Colors.transparent,
                                      borderWidth: 0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // 3. RIGHT FLANK: ACCESSIBLE SPLIT PADDLE
                SizedBox(
                  height: 40, 
                  width: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: isLapTriggerActive
                          ? AppColors.coreAccentBlue 
                          : AppColors.switchBackgroundUnselected,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    onPressed: isLapTriggerActive ? onLapPressed : null,
                    child: StadiumTrackLapIcon(
                      size: 26, 
                      color: isLapTriggerActive ? AppColors.textSelected : AppColors.mutedLabel,
                    ),
                  ),
                ),
              ],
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
    
    // 5. EXTENDED RIGHT TRACK SECTION: Creeps further left to elongate the straightaway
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

    // NUDGED LEFT ARROWHEAD: Shifted slightly to the left to open up the gap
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