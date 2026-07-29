import '../../infrastructure/data_providers/user_data.dart';
import '../../domain/entities/swimmer_state.dart';

/// Telemetry Injection Rig (Mock Data Harness)
///
/// Simulates a hardware-in-the-loop signal generator to inject synthetic, 
/// realistic swim trial lap times into [UserData] for instant UI validation.
///
/// Note: A "lap" is defined as a full round-trip (there and back, 50m total) 
/// because the coach remains stationary at the starting bank.
class MockSwimInjector {
  
  /// Injects a complete 5-swimmer testing roster representing distinct physical profiles.
  /// Pace Window: 1:10/100m (35.0s per 50m lap) to 2:00/100m (60.0s per 50m lap).
  static void injectFullRoster(UserData userData) {
    const int poolLengthMeters = 25; 
    const int distanceLongMeters = 400; 
    const int distanceShortMeters = 200; 

    _initializeTestRig(userData, poolLengthMeters, distanceLongMeters, distanceShortMeters);

    _injectPerfectSwimmer(userData);
    _injectBlowoutAthlete(userData);
    _injectNegativeSplitter(userData);
    _injectSlowSteady(userData);
    _injectEnduranceEngine(userData);
  }

  // --- PRIVATE HARNESS SETUP ---

  static void _initializeTestRig(UserData userData, int pool, int longDist, int shortDist) {
    userData.swimmerNames.clear();
    userData.longSwimmers.clear();
    userData.shortSwimmers.clear();

    final List<String> testRoster = [
      'The Perfect Swimmer',
      'The Blowout Athlete',
      'The Negative Splitter',
      'Slow and Steady',
      'The Endurance Engine'
    ];

    userData.saveData(testRoster, testRoster.length);
    userData.poolLength = pool;
    userData.distanceToSwimLong = longDist;
    userData.distanceToSwimShort = shortDist;
    userData.selectedUnit = 'meters';

    _ensureStorageCapacity(userData, testRoster.length);
  }

  static void _ensureStorageCapacity(UserData userData, int targetCapacity) {
    while (userData.finalTimesLong.length < targetCapacity) {
      userData.finalTimesLong.add(0);
      userData.isTimerRunningLong.add(false);
      userData.millisecondsList.add(0);
      
      userData.finalTimesShort.add(0);
      userData.isTimerRunningShort.add(false);
      userData.millisecondsListShort.add(0);
    }
  }

  // --- INDIVIDUAL TELEMETRY PROFILE GENERATORS ---

  static void _injectPerfectSwimmer(UserData userData) {
    // Pace: Exactly 1:20 per 100m -> 40.0s (40,000ms) per 50m lap
    const int pacePerLapMs = 40000;
    
    // 200m = 4 laps of 50m | 400m = 8 laps of 50m
    final longLaps = _generateConstantPaceLaps(laps: 8, lapDurationMs: pacePerLapMs);
    final shortLaps = _generateConstantPaceLaps(laps: 4, lapDurationMs: pacePerLapMs);
    
    _transmitTelemetry(userData, 0, 'The Perfect Swimmer', longLaps, shortLaps);
  }

  static void _injectBlowoutAthlete(UserData userData) {
    // Short 200m: Fast and controlled (36.0s per 50m lap = 1:12/100m)
    final shortLaps = _generateConstantPaceLaps(laps: 4, lapDurationMs: 36000);

    // Long 400m: Starts aggressively (36s), then violently degrades past 60s per lap
    final List<int> splitsMs = [
      36000, 37000, // First 100m (~1:13/100m)
      44000, 48000, // Second 100m (Fatigue sets in)
      54000, 60000, // Third 100m (Severe degradation)
      69000, 78000  // Final 100m (Complete exhaustion)
    ];
    final longLaps = _accumulateSplits(splitsMs);

    _transmitTelemetry(userData, 1, 'The Blowout Athlete', longLaps, shortLaps);
  }

  static void _injectNegativeSplitter(UserData userData) {
    // Short 200m: Conservative start (44s = 1:28/100m), strong finish (36s = 1:12/100m)
    final shortSplits = [44000, 42000, 38000, 36000];
    final shortLaps = _accumulateSplits(shortSplits);

    // Long 400m: Progressive acceleration from 48s (1:36/100m) down to 35s (1:10/100m)
    final longSplits = [
      48000, 47000, // 100m
      44000, 42000, // 200m
      39000, 37000, // 300m
      36000, 35000  // 400m (Final sprint)
    ];
    final longLaps = _accumulateSplits(longSplits);

    _transmitTelemetry(userData, 2, 'The Negative Splitter', longLaps, shortLaps);
  }

  static void _injectSlowSteady(UserData userData) {
    // Consistent ~2:00 per 100m pace (60.0s per 50m lap) with minor biological jitter
    final shortSplits = [59800, 60200, 60000, 59900];
    final longSplits = [60000, 59800, 60200, 60100, 59900, 60000, 60300, 59700];

    _transmitTelemetry(userData, 3, 'Slow and Steady', 
      _accumulateSplits(longSplits), 
      _accumulateSplits(shortSplits)
    );
  }

  static void _injectEnduranceEngine(UserData userData) {
    // Short set: Clunky rhythm (56.0s per 50m lap = 1:52/100m)
    final shortLaps = _generateConstantPaceLaps(laps: 4, lapDurationMs: 56000);

    // Long set: Settles into an efficient aerobic diesel groove (46.0s per 50m lap = 1:32/100m)
    final longLaps = _generateConstantPaceLaps(laps: 8, lapDurationMs: 46000);

    _transmitTelemetry(userData, 4, 'The Endurance Engine', longLaps, shortLaps);
  }

  // --- MATHEMATICAL UTILITIES ---

  static List<int> _generateConstantPaceLaps({required int laps, required int lapDurationMs}) {
    return List<int>.generate(laps, (index) => (index + 1) * lapDurationMs);
  }

  static List<int> _accumulateSplits(List<int> splits) {
    int runningTotal = 0;
    return splits.map((split) {
      runningTotal += split;
      return runningTotal;
    }).toList();
  }

  static void _transmitTelemetry(
    UserData userData,
    int index,
    String name,
    List<int> longLaps,
    List<int> shortLaps,
  ) {
    _updateSwimmerTrial(
      userData: userData,
      index: index,
      name: name,
      laps: longLaps,
      targetDistance: userData.distanceToSwimLong,
      isLongTrial: true,
    );

    _updateSwimmerTrial(
      userData: userData,
      index: index,
      name: name,
      laps: shortLaps,
      targetDistance: userData.distanceToSwimShort,
      isLongTrial: false,
    );
  }

  static void _updateSwimmerTrial({
    required UserData userData,
    required int index,
    required String name,
    required List<int> laps,
    required int targetDistance,
    required bool isLongTrial,
  }) {
    final state = SwimmerState(
      index: index,
      name: name,
      lapTimes: laps,
      distanceSwum: targetDistance,
      status: SwimmerStatus.completed,
      currentElapsedTime: laps.last,
    );

    if (isLongTrial) {
      userData.updateLongSwimmerState(index, state);
      userData.finalTimesLong[index] = laps.last;
      userData.isTimerRunningLong[index] = false;
    } else {
      userData.updateShortSwimmerState(index, state);
      userData.finalTimesShort[index] = laps.last;
      userData.isTimerRunningShort[index] = false;
    }
  }
}