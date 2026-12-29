import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:css_timer_1/domain/entities/swimmer_state.dart';
import 'package:css_timer_1/infrastructure/data_providers/user_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('restores session settings, swimmer results, and roster', () async {
    final original = UserData(swimmerNames: []);
    original.saveData(['Alex'], 1);
    original.updatePoolLength(50);
    original.updateSelectedUnit('yards');
    original.distanceToSwimLong = 800;
    original.distanceToSwimShort = 400;
    original.updateLongSwimmerState(
      0,
      const SwimmerState(
        index: 0,
        name: 'Alex',
        lapTimes: [12000, 11500],
        currentElapsedTime: 23500,
        distanceSwum: 100,
        status: SwimmerStatus.active,
      ),
    );
    await original.persistSession();

    final restored = UserData(swimmerNames: []);
    await restored.restoreSession();

    expect(restored.swimmerNames, ['Alex']);
    expect(restored.poolLength, 50);
    expect(restored.selectedUnit, 'yards');
    expect(restored.distanceToSwimLong, 800);
    expect(restored.distanceToSwimShort, 400);
    expect(restored.longSwimmers.single.lapTimes, [12000, 11500]);
    expect(restored.longSwimmers.single.currentElapsedTime, 23500);

    original.dispose();
    restored.dispose();
  });

  test(
    'resumes a running clock including time since the last snapshot',
    () async {
      final original = UserData(swimmerNames: []);
      original.saveData(['Alex'], 1);
      original.startTimer(0);
      await original.persistSession();

      await Future<void>.delayed(const Duration(milliseconds: 150));

      final restored = UserData(swimmerNames: []);
      await restored.restoreSession();

      expect(restored.isTimerRunningLong.single, isTrue);
      expect(restored.millisecondsList.single, greaterThanOrEqualTo(100));

      original.stopTimer(0);
      restored.stopTimer(0);
      original.dispose();
      restored.dispose();
    },
  );
}
