import 'package:flutter/material.dart';
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';
import '../theme/app_colors.dart';
import 'css_pacing_graph.dart';

enum VisualizationMode { times, pacing }

class SwimmerResultCard extends StatefulWidget {
  final SwimmerTestResult result;
  final CalculateCSS calculateCSS;
  final FormatDuration formatter;
  final int distanceLong;
  final int distanceShort;
  final String unit;
  final int poolLength;

  const SwimmerResultCard({
    super.key,
    required this.result,
    required this.calculateCSS,
    required this.formatter,
    required this.distanceLong,
    required this.distanceShort,
    required this.unit,
    required this.poolLength,
  });

  @override
  State<SwimmerResultCard> createState() => _SwimmerResultCardState();
}

// 🚀 STEP 1: Mix in AutomaticKeepAliveClientMixin to hold state in memory
class _SwimmerResultCardState extends State<SwimmerResultCard>
    with AutomaticKeepAliveClientMixin {
  VisualizationMode _currentMode = VisualizationMode.times;

  // 🚀 STEP 2: Override wantKeepAlive to force the ListView carousel to retain this card's state
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    // 🚀 STEP 3: Invoke super.build(context) as required by the mixin contract
    super.build(context);

    final String unitSuffix = widget.unit == 'meters' ? 'm' : 'yd';

    // Calculate critical velocity (CSS value in decimal seconds per 100m/yd)
    final double cssVal = widget.calculateCSS.execute(
      longTimeMs: widget.result.finalTimeLong,
      shortTimeMs: widget.result.finalTimeShort,
      longDistanceMeters: widget.distanceLong,
      shortDistanceMeters: widget.distanceShort,
    );

    // Convert CSS speed (time per 100m) to pure seconds-per-meter metric for plotting
    final double cssPaceSecondsPerMeter = cssVal / 100.0;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Block: Identity and CSS Setpoint Output
           Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Constrained Swimmer Name: Truncates with '...' if space runs out
                Expanded(
                  child: Text(
                    widget.result.swimmerName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                
                // 2. Clearancer Spacing
                const SizedBox(width: 8),

                // 3. Rigid Badge: Always pinned safely to the right
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Text(
                    'CSS: ${widget.formatter.formatCss(cssVal)}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // Time Summaries Block
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.distanceLong}$unitSuffix Trial Time', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(widget.formatter.execute(widget.result.finalTimeLong), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.distanceShort}$unitSuffix Trial Time', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(widget.formatter.execute(widget.result.finalTimeShort), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Section Header and Mode Selection Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _currentMode == VisualizationMode.times ? 'Lap Split Breakdown' : 'Pacing Deviation from CSS',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                // Compact Segmented Switch Board
                SizedBox(
                  height: 28,
                  child: ToggleButtons(
                    isSelected: [
                      _currentMode == VisualizationMode.times,
                      _currentMode == VisualizationMode.pacing,
                    ],
                    onPressed: (index) {
                      setState(() {
                        _currentMode = index == 0 ? VisualizationMode.times : VisualizationMode.pacing;
                      });
                    },
                    borderRadius: BorderRadius.circular(6),
                    selectedColor: AppColors.textSelected,
                    fillColor: AppColors.switchBackgroundSelected,
                    color: AppColors.mutedLabel,
                    constraints: const BoxConstraints(minWidth: 56, minHeight: 24),
                    children: const [
                      Text('Times', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      Text('Pacing', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Routed Output View: Split Columns OR Telemetry Plot
            if (_currentMode == VisualizationMode.times) ...[
              if (widget.result.lapTimesLong.isNotEmpty || widget.result.lapTimesShort.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.result.lapTimesLong.isNotEmpty)
                      Expanded(
                        child: _buildLapSection('${widget.distanceLong}$unitSuffix Splits', widget.result.lapTimesLong, unitSuffix),
                      ),
                    if (widget.result.lapTimesShort.isNotEmpty)
                      Expanded(
                        child: _buildLapSection('${widget.distanceShort}$unitSuffix Splits', widget.result.lapTimesShort, unitSuffix),
                      ),
                  ],
                ),
            ] else ...[
              // The Oscilloscope Visualisation
              CssPacingGraph(
                lapTimesLong: widget.result.lapTimesLong,
                lapTimesShort: widget.result.lapTimesShort,
                cssPaceSecondsPerMeter: cssPaceSecondsPerMeter,
                poolLength: widget.poolLength,
                unitSuffix: unitSuffix,
                distanceLong: widget.distanceLong,
                distanceShort: widget.distanceShort,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLapSection(String title, List<int> lapTimes, String unitSuffix) {
    return Container(
      margin: const EdgeInsets.only(right: 6.0),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title, 
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: lapTimes.asMap().entries.map((entry) {
              final int index = entry.key;
              final int ms = entry.value;
              final int cumulativeDistance = (index + 1) * widget.poolLength * 2;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        '$cumulativeDistance$unitSuffix:',
                        style: TextStyle(
                          fontSize: 11, 
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      widget.formatter.execute(ms),
                      style: const TextStyle(
                        fontSize: 11, 
                        fontFamily: 'Courier',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}