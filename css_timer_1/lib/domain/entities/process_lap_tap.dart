import '../entities/swimmer_state.dart';

class ProcessLapTap {
  const ProcessLapTap();

  SwimmerState execute({
    required SwimmerState currentSwimmer,
    required int currentTimestampMs,
    required int poolLength,
    required int targetDistance,
  }) {
    final updatedLaps = List<int>.from(currentSwimmer.lapTimes)..add(currentTimestampMs);
    final updatedDistance = currentSwimmer.distanceSwum + (poolLength * 2);
    
    final isFinished = updatedDistance >= targetDistance;

    return currentSwimmer.copyWith(
      lapTimes: updatedLaps,
      distanceSwum: updatedDistance,
      status: isFinished ? SwimmerStatus.completed : SwimmerStatus.active,
      isHighlighted: true,
    );
  }
}
