import 'package:flutter/material.dart';

class TimeDisplay extends StatelessWidget {
  final int milliseconds;
  final double borderWidth; // Add borderWidth parameter
  final Color borderColor; // Add borderColor parameter
  final BorderRadius borderRadius; // Add borderRadius parameter

  const TimeDisplay({
    super.key,
    required this.milliseconds,
    this.borderWidth = 2.0, // Default border width
    this.borderColor = Colors.blue, // Default border color
    this.borderRadius = const BorderRadius.all(Radius.circular(10.0)), // Default border radius
  });

  @override
  Widget build(BuildContext context) {
    final minutes = (milliseconds ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((milliseconds % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = ((milliseconds % 1000) ~/ 10).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius, // Use borderRadius parameter
        border: Border.all(color: borderColor, width: borderWidth), // Set border width and color
      ),
      child: Text('$minutes:$seconds:$millis'),
    );
  }
}
