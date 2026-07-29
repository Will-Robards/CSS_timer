import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';

/// A professional-grade, relative error-delta telemetry instrument.
///
/// Behaves like a hardware center-zero balance gauge, plotting swimmer pacing 
/// deviations directly above (faster) or below (slower) the CSS baseline.
class CssPacingGraph extends StatelessWidget {
  final List<int> lapTimesLong;
  final List<int> lapTimesShort;
  final double cssPaceSecondsPerMeter;
  final int poolLength;
  final String unitSuffix;
  final int distanceLong;
  final int distanceShort;

  const CssPacingGraph({
    super.key,
    required this.lapTimesLong,
    required this.lapTimesShort,
    required this.cssPaceSecondsPerMeter,
    required this.poolLength,
    required this.unitSuffix,
    this.distanceLong = 400,
    this.distanceShort = 200,
  });

  /// Maps raw cumulative stopwatch intervals into discrete split deltas relative to CSS.
  List<FlSpot> _calculatePacingDeltas(List<int> lapTimes, int totalDistance) {
    if (cssPaceSecondsPerMeter <= 0 || lapTimes.isEmpty) return [];

    final List<FlSpot> spots = [];
    final double distancePerSplit = totalDistance / lapTimes.length;
    final double targetSplitSeconds = distancePerSplit * cssPaceSecondsPerMeter;

    for (int index = 0; index < lapTimes.length; index++) {
      final double cumulativeDistance = (index + 1) * distancePerSplit;
      
      final int currentCumulativeMs = lapTimes[index];
      final int previousCumulativeMs = index == 0 ? 0 : lapTimes[index - 1];
      final double actualSplitSeconds = (currentCumulativeMs - previousCumulativeMs) / 1000.0;

      // Delta Calibration: Target - Actual
      final double timeDeltaSeconds = targetSplitSeconds - actualSplitSeconds;
      
      spots.add(FlSpot(cumulativeDistance, timeDeltaSeconds));
    }

    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> longTrackSpots = _calculatePacingDeltas(lapTimesLong, distanceLong);
    final List<FlSpot> shortTrackSpots = _calculatePacingDeltas(lapTimesShort, distanceShort);
    final List<FlSpot> allSpots = [...longTrackSpots, ...shortTrackSpots];

    double minY = -2.0;
    double maxY = 2.0;
    double verticalInterval = 1.0;

    if (allSpots.isNotEmpty) {
      double lowestVal = allSpots.first.y;
      double highestVal = allSpots.first.y;

      for (final spot in allSpots) {
        if (spot.y < lowestVal) lowestVal = spot.y;
        if (spot.y > highestVal) highestVal = spot.y;
      }

      final double rawSpan = highestVal - lowestVal;
      if (rawSpan > 12.0) {
        verticalInterval = 3.0;
      } else if (rawSpan > 6.0) {
        verticalInterval = 2.0;
      } else {
        verticalInterval = 1.0;
      }

      minY = ((lowestVal / verticalInterval).floor() - 1) * verticalInterval;
      maxY = ((highestVal / verticalInterval).ceil() + 1) * verticalInterval;
      
      if (minY > 0) minY = 0.0;
      if (maxY < 0) maxY = 0.0;
    }

    final double xAxisStep = lapTimesLong.isNotEmpty 
        ? (distanceLong / lapTimesLong.length) 
        : (poolLength * 2).toDouble();
    final double maxXValue = distanceLong.toDouble();

    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(right: 16.0, top: 12.0, bottom: 8.0),
        child: LineChart(
          LineChartData(
            // 🛠️ TOOLTIP SIGNAL CONDITIONER:
            lineTouchData: LineTouchData(
              enabled: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (List<LineBarSpot> touchedSpots) {
                  return touchedSpots.map((barSpot) {
                    final double deltaSeconds = barSpot.y;
                    
                    // Quantise display to 1 decimal place
                    final String formattedValue = deltaSeconds.abs().toStringAsFixed(1);
                    
                    // Format sign (+ for slower, - for faster, matching graph axis)
                    final String signPrefix = deltaSeconds > 0 
                        ? '-' 
                        : (deltaSeconds < 0 ? '+' : '');

                    return LineTooltipItem(
                      '$signPrefix${formattedValue}s',
                      TextStyle(
                        color: barSpot.bar.color ?? Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            minX: 0,
            maxX: maxXValue,
            minY: minY,
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              horizontalInterval: verticalInterval,
              verticalInterval: xAxisStep,
              getDrawingHorizontalLine: (value) => FlLine(
                color: value == 0 
                    ? AppColors.cssBaseline 
                    : AppColors.borderUnselected.withValues(alpha: 0.15),
                strokeWidth: value == 0 ? 2.0 : 0.5,
                dashArray: value == 0 ? null : [4, 4],
              ),
              getDrawingVerticalLine: (value) => FlLine(
                color: AppColors.borderUnselected.withValues(alpha: 0.15),
                strokeWidth: 0.5,
                dashArray: const [4, 4],
              ),
            ),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  interval: xAxisStep,
                  getTitlesWidget: (value, meta) {
                    if (value <= 0 || value > maxXValue) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        '${value.toInt()}$unitSuffix',
                        style: const TextStyle(fontSize: 9, color: AppColors.mutedLabel),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: verticalInterval,
                  reservedSize: 42,
                  getTitlesWidget: (value, meta) {
                    if (value < minY || value > maxY) return const SizedBox.shrink();

                    if (value == 0) {
                      return const Center(
                        child: Text(
                          'CSS', 
                          style: TextStyle(
                            fontSize: 9, 
                            fontWeight: FontWeight.bold, 
                            color: AppColors.cssBaseline
                          ),
                        ),
                      );
                    }
                    
                    final int secondsDisplay = value.toInt();
                    final String relativeLabel = secondsDisplay > 0 
                        ? '-$secondsDisplay.0s' 
                        : '+${secondsDisplay.abs()}.0s';
                    
                    return Center(
                      child: Text(
                        relativeLabel,
                        style: const TextStyle(fontSize: 9, color: AppColors.mutedLabel),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              if (longTrackSpots.isNotEmpty)
                LineChartBarData(
                  spots: longTrackSpots,
                  isCurved: false,
                  color: AppColors.longSwimTrack,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(show: false),
                ),
              if (shortTrackSpots.isNotEmpty)
                LineChartBarData(
                  spots: shortTrackSpots,
                  isCurved: false,
                  color: AppColors.shortSwimTrack,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(show: false),
                ),
            ],
          ),
        ),
      ),
    );
  }
}