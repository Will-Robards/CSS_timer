import 'package:flutter/material.dart';
import '../../domain/usecases/format_duration.dart';

class DurationTextView extends StatelessWidget {
  final int durationMs;
  final double borderWidth; // Retained as an unused parameter stub to prevent signature breakages
  final Color borderColor; // Retained as an unused parameter stub to prevent signature breakages
  final FormatDuration formatter;

  const DurationTextView({
    super.key,
    required this.durationMs,
    this.borderWidth = 2.0,
    this.borderColor = Colors.blue,
    this.formatter = const FormatDuration(), // Keeps your clean domain use case intact!
  });

  @override
  Widget build(BuildContext context) {
    // 🚀 FIXED: Read the parent theme color dynamically. 
    // This lets the numbers toggle between black and freeze-green instantly.
    final TextStyle parentTextStyle = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();

    return Text(
      formatter.execute(durationMs), // Pure operational formatting rule execution
      style: parentTextStyle.copyWith(
        fontFamily: 'Courier', // Enforces stable monospaced character spacing to eliminate jitter
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}