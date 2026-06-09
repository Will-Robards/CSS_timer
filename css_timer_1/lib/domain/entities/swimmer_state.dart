import 'package:flutter/material.dart'; // Only for structural domain color representations if necessary, or better yet, keep it pure text/status

enum SwimmerStatus { active, completed, resting }

class SwimmerState {
  final int index;
  final String name;
  final List<int> lapTimes;
  final int currentElapsedTime;
  final int distanceSwum;
  final SwimmerStatus status;
  final bool isHighlighted;

  const SwimmerState({
    required this.index,
    required this.name,
    required this.lapTimes,
    required this.currentElapsedTime,
    required this.distanceSwum,
    this.status = SwimmerStatus.resting,
    this.isHighlighted = false,
  });

  SwimmerState copyWith({
    List<int>? lapTimes,
    int? currentElapsedTime,
    int? distanceSwum,
    SwimmerStatus? status,
    bool? isHighlighted,
  }) {
    return SwimmerState(
      index: index,
      name: name,
      lapTimes: lapTimes ?? this.lapTimes,
      currentElapsedTime: currentElapsedTime ?? this.currentElapsedTime,
      distanceSwum: distanceSwum ?? this.distanceSwum,
      status: status ?? this.status,
      isHighlighted: isHighlighted ?? this.isHighlighted,
    );
  }
}
