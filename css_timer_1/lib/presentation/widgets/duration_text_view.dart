import 'package:flutter/material.dart';
import '../../domain/usecases/format_duration.dart';

class DurationTextView extends StatelessWidget {
  final int durationMs;
  final double borderWidth; // Retained as an unused parameter stub to prevent signature breakages
  final Color borderColor; // Retained as an unused parameter stub to prevent signature breakages
  final FormatDuration formatter;
  final bool showMilliseconds; // 1. Added control signal terminal

  const DurationTextView({
    super.key,
    required this.durationMs,
    this.borderWidth = 2.0,
    this.borderColor = Colors.blue,
    this.formatter = const FormatDuration(),
    this.showMilliseconds = true, // 2. Defaults to true for full precision
  });

  @override
  Widget build(BuildContext context) {
    // Read the parent theme color dynamically so numbers toggle states cleanly
    final TextStyle parentTextStyle = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();

    return Text(
      // 3. Forward the signal to the domain formatter engine
      formatter.execute(durationMs, showMilliseconds: showMilliseconds), 
      style: parentTextStyle.copyWith(
        fontFamily: 'Courier', // Enforces monospaced character spacing to eliminate jitter
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}