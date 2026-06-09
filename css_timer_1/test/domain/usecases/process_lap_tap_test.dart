import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer/domain/entities/swimmer_state.dart';
import 'package:css_timer/domain/usecases/process_lap_tap.dart';

void main() {
  late ProcessLapTap sut;

  setUp(() {
    sut = const ProcessLapTap();
  });

  test('should accurately accumulate lap times and track distances in pairs', () {
    // Arrange: Swimmer at 0m in a 25m pool (Lap loop = 50m). Target is 100m.
    final initialSwimmer = SwimmerState(
      index: 0,
      name: 'Sarah',
      lapTimes: [],
      currentElapsedTime: 45000,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
    );

    // Act: Record first lap tap at 45 seconds (45,000ms)
    final step1 = sut.execute(
      currentSwimmer: initialSwimmer,
      currentTimestampMs: 45000,
      poolLength: 25,
      targetDistance: 100,
    );

    // Assert: Distance should jump to 50m, status should turn active
    expect(step1.distanceSwum, equals(50));
    expect(step1.lapTimes.last, equals(45000));
    expect(step1.status, equals(SwimmerStatus.active));
    expect(step1.isHighlighted, isTrue);

    // Act: Record second lap tap at 92 seconds (92,000ms)
    final step2 = sut.execute(
      currentSwimmer: step1,
      currentTimestampMs: 92000,
      poolLength: 25,
      targetDistance: 100,
    );

    // Assert: Target 100m reached, status must flag as completed
    expect(step2.distanceSwum, equals(100));
    expect(step2.status, equals(SwimmerStatus.completed));
  });
}
