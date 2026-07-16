import 'package:flutter/material.dart';
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';

class SwimmerResultCard extends StatelessWidget {
  final SwimmerTestResult result;
  final CalculateCSS calculateCSS;
  final FormatDuration formatter;
  final int distanceLong;
  final int distanceShort;
  final String unit;
  final int poolLength; // NEW PROPERTY: Adding the pool length baseline to the hardware harness

  const SwimmerResultCard({
    super.key,
    required this.result,
    required this.calculateCSS,
    required this.formatter,
    required this.distanceLong,
    required this.distanceShort,
    required this.unit,
    required this.poolLength, // Injected via constructor
  });

  @override
  Widget build(BuildContext context) {
    final String unitSuffix = unit == 'meters' ? 'm' : 'yd';

    final cssVal = calculateCSS.execute(
      longTimeMs: result.finalTimeLong,
      shortTimeMs: result.finalTimeShort,
      longDistanceMeters: distanceLong,
      shortDistanceMeters: distanceShort,
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Name & CSS Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  result.swimmerName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Text(
                    'CSS: ${formatter.formatCss(cssVal)}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // Time Summaries
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$distanceLong$unitSuffix Trial Time', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(formatter.execute(result.finalTimeLong), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$distanceShort$unitSuffix Trial Time', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(formatter.execute(result.finalTimeShort), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Lap Split Breakdown Section
            if (result.lapTimesLong.isNotEmpty || result.lapTimesShort.isNotEmpty) ...[
              Text('Lap Split Breakdown', style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (result.lapTimesLong.isNotEmpty)
                    Expanded(
                      child: _buildLapSection('$distanceLong$unitSuffix Splits', result.lapTimesLong, unitSuffix),
                    ),
                  if (result.lapTimesShort.isNotEmpty)
                    Expanded(
                      child: _buildLapSection('$distanceShort$unitSuffix Splits', result.lapTimesShort, unitSuffix),
                    ),
                ],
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
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: lapTimes.asMap().entries.map((entry) {
              final int index = entry.key;
              final int ms = entry.value;
              final int cumulativeDistance = (index + 1) * poolLength * 2;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start, // Tightens layout from left to right
                  children: [
                    // A fixed-width block anchors the distance label, preventing column wobble
                    SizedBox(
                      width: 52, 
                      child: Text(
                        '$cumulativeDistance$unitSuffix:',
                        style: TextStyle(
                          fontSize: 11, 
                          color: Colors.grey.shade600, 
                          fontWeight: FontWeight.w500
                        ),
                      ),
                    ),
                    // Timestamps sit right next door, aligned in a perfect, scannable column
                    Text(
                      formatter.execute(ms),
                      style: const TextStyle(
                        fontSize: 11, 
                        fontFamily: 'Courier', 
                        fontWeight: FontWeight.bold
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