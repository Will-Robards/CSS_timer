import 'package:flutter/material.dart';
import 'dart:async';

class PlayButton extends StatefulWidget {
  final VoidCallback onPressed;
  final ValueChanged<int> onTimeUpdate; // Add this parameter
  final ValueChanged<int> onLapPressed; // Change this parameter to pass the current time
  final bool canStart; // Add canStart parameter
  final bool isRunning;
  final int milliseconds;

  const PlayButton({
    super.key,
    required this.onPressed,
    required this.onTimeUpdate,
    required this.onLapPressed, // Change this parameter to pass the current time
    required this.canStart, // Add canStart parameter
    this.isRunning = false,
    this.milliseconds = 0,
  });

  @override
  PlayButtonState createState() => PlayButtonState(); // Make class public
}

class PlayButtonState extends State<PlayButton> { // Make class public
  Timer? _timer;
  int _milliseconds = 0;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _isRunning = widget.isRunning;
    _milliseconds = widget.milliseconds; // Restore from model
  }

  @override
  void didUpdateWidget(covariant PlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.milliseconds != oldWidget.milliseconds) {
      _milliseconds = widget.milliseconds; // Sync with model on update
    }
    if (widget.isRunning != oldWidget.isRunning) {
      _isRunning = widget.isRunning;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _isRunning = true;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _milliseconds += 100;
        widget.onTimeUpdate(_milliseconds);
      });
    });
  }

  void stopTimer() { // Expose method to stop timer
    _timer?.cancel(); // Stop the timer
    _isRunning = false; // Ensure _isRunning is set to false
    setState(() {
      // Do not reset the time here
    });
  }

  void resetButton() { // Expose method to reset button state
    setState(() {
      _isRunning = false;
      _milliseconds = 0; // Reset time here
      widget.onTimeUpdate(_milliseconds); // Reset time
    });
  }

  bool isRunning() {
    return _isRunning;
  }

  @override
  void dispose() {
    _timer?.cancel(); // Ensure the timer is stopped when the widget is disposed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(_isRunning ? Icons.flag : Icons.play_arrow), // Display play triangle when timer has not yet started
          onPressed: () {
            if (_isRunning) {
              widget.onLapPressed(_milliseconds); // Use current value
            } else if (widget.canStart) { // Check if the timer can start
              widget.onPressed();
              if (!_isRunning) {
                _startTimer();
              }
            }
          },
        ),
      ],
    );
  }
}
