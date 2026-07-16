import '../entities/swimmer_state.dart';

class ProcessLapTap {
  const ProcessLapTap();

  /// Executes the business rules for recording a lap timestamp.
  /// Returns a structurally updated, immutable copy of the SwimmerState.
  SwimmerState execute({
    required SwimmerState currentSwimmer,
    required int currentTimestampMs,
    required int poolLength,
    required int targetDistance,
  }) {
    // Defensive Guard: If an athlete has already completed their trial, 
    // ignore accidental double-taps from a high-pressure coach.
    if (currentSwimmer.status == SwimmerStatus.completed) {
      return currentSwimmer;
    }

    // Capture the lap time as a distinct snapshot
    final updatedLaps = List<int>.from(currentSwimmer.lapTimes)..add(currentTimestampMs);

    // Business Rule: Every lap represents a "there and back" loop, 
    // so the distance increases by exactly twice the pool length.
    final updatedDistance = currentSwimmer.distanceSwum + (poolLength * 2);
    
    // Evaluate the completion invariant condition
    final bool isFinished = updatedDistance >= targetDistance;

    return currentSwimmer.copyWith(
      lapTimes: updatedLaps,
      distanceSwum: updatedDistance,
      status: isFinished ? SwimmerStatus.completed : SwimmerStatus.active,
      isHighlighted: true,
    );
  }
}
