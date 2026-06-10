import 'package:flutter/material.dart';
import '../../domain/usecases/format_duration.dart';

class DurationTextView extends StatelessWidget {
  final int durationMs;
  final double borderWidth;
  final Color borderColor;
  final FormatDuration formatter;

  const DurationTextView({
    super.key,
    required this.durationMs,
    this.borderWidth = 2.0,
    this.borderColor = Colors.blue,
    this.formatter = const FormatDuration(), // Injected domain abstraction policy
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: borderColor, 
          width: borderWidth,
        ),
      ),
      child: Text(
        formatter.execute(durationMs), // Pure operational layout formatting invocation
        style: const TextStyle(
          fontFamily: 'Courier', // Enforces stable character spacing for active stopwatches
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}
