import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer_1/domain/entities/swimmer_state.dart'; // Corrected package signature
import 'package:css_timer_1/domain/usecases/process_lap_tap.dart'; // Corrected package signature

void main() {
  late ProcessLapTap sut;

  setUp(() {
    sut = const ProcessLapTap();
  });

  group('ProcessLapTap Use Case Protocol Matrix', () {
    test('should accumulate lap timestamps and double pool length per loop', () {
      final initialSwimmer = SwimmerState(
        index: 0,
        name: 'Duncan Scott',
        lapTimes: const [],
        currentElapsedTime: 31000,
        distanceSwum: 0,
        status: SwimmerStatus.resting,
      );

      final step1 = sut.execute(
        currentSwimmer: initialSwimmer,
        currentTimestampMs: 31000,
        poolLength: 25,
        targetDistance: 100,
      );

      expect(step1.distanceSwum, equals(50));
      expect(step1.status, equals(SwimmerStatus.active));
    });

    test('should snap status to completed when target distance is reached', () {
      final midWaySwimmer = SwimmerState(
        index: 0,
        name: 'Duncan Scott',
        lapTimes: const [31000],
        currentElapsedTime: 62500,
        distanceSwum: 50,
        status: SwimmerStatus.active,
      );

      final step2 = sut.execute(
        currentSwimmer: midWaySwimmer,
        currentTimestampMs: 62500,
        poolLength: 25,
        targetDistance: 100,
      );

      expect(step2.distanceSwum, equals(100));
      expect(step2.status, equals(SwimmerStatus.completed));
    });
  });
}