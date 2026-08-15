import 'package:flutter/material.dart';
import '../../domain/entities/pool_config.dart';
import '../theme/app_colors.dart';

class DistanceSwumDisplay extends StatelessWidget {
  final int distance;
  final MeasurementUnit unit;

  const DistanceSwumDisplay({
    super.key,
    required this.distance,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    // 🚀 CALCULATED SYSTEM BOUNDARY: 
    // An explicit width block ensures enough horizontal territory to comfortably frame
    // 3 characters + unit string tags (e.g., '150m', '400yd') without causing box jitter.
    return Container(
      width: 58, 
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.timerProgressTrack.withValues(alpha: 0.25), 
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$distance${unit.compactSymbol}',
        style: const TextStyle(
          fontSize: 13, 
          fontWeight: FontWeight.bold, 
          color: AppColors.structuralText,
          fontFamily: 'Courier', // Guarantees identical horizontal cell spacing
        ),
      ),
    );
  }
}