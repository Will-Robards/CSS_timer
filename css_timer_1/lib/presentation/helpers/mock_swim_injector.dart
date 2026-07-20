import '../../infrastructure/data_providers/user_data.dart';
import '../../domain/entities/swimmer_state.dart';

/// Telemetry Injection Rig (Mock Data Harness)
///
/// Simulates a hardware-in-the-loop signal generator to inject synthetic, 
/// realistic swim trial lap times into [UserData] for instant UI validation.
class MockSwimInjector {
  
  /// Injects a complete 5-swimmer testing roster representing distinct physical profiles.
  static void injectFullRoster(UserData userData) {
    const int poolLength = 25; 
    const int distanceLong = 400; 
    const int distanceShort = 200; 

    _resetStateEngine(userData, poolLength, distanceLong, distanceShort);

    // --- TRANSMIT SYNTHETIC TELEMETRY PACKETS ---
    _injectPerfectSwimmer(userData);
    _injectBlowoutAthlete(userData);
    _injectNegativeSplitter(userData);
    _injectSlowSteady(userData);
    _injectEnduranceEngine(userData); // ✅ New Use Case: Reverse Profile
  }

  // --- PRIVATE CORE SCAFFOLDING METHODS ---

  static void _resetStateEngine(UserData userData, int pool, int longDist, int shortDist) {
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

    _alignInternalDataArrays(userData, testRoster.length);
  }

  static void _alignInternalDataArrays(UserData userData, int rosterSize) {
    while (userData.finalTimesLong.length < rosterSize) {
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
    // 50-second flat pacing split per 50m (25s per 25m lap)
    final longLaps = _generateLinearLaps(8, 25000);
    final shortLaps = _generateLinearLaps(4, 25000);
    _applySwimmerTelemetry(userData, 0, 'The Perfect Swimmer', longLaps, shortLaps);
  }

  static void _injectBlowoutAthlete(UserData userData) {
    // Short 200m trial: Fresh and fast (23s per lap)
    final shortLaps = _generateLinearLaps(4, 23000);

    // Long 400m trial: Starts steady for 200m (4 laps at 24s), then fatigue hits heavily
    final List<int> longLaps = [];
    int totalTime = 0;
    final List<int> splits = [24000, 24500, 24600, 24700, 28000, 32000, 36000, 42000];
    for (final split in splits) {
      totalTime += split;
      longLaps.add(totalTime);
    }

    _applySwimmerTelemetry(userData, 1, 'The Blowout Athlete', longLaps, shortLaps);
  }

  static void _injectNegativeSplitter(UserData userData) {
    // Short 200m trial: Steps up the effort halfway (26s, 26s, 24s, 24s)
    final List<int> shortLaps = _compileCumulativeLaps([26000, 26000, 24000, 23500]);

    // Long 400m trial: Steady for first 200m (27s), increases at 200m (25s), increases again at 300m (23s)
    final List<int> longSplits = [27000, 27000, 27000, 27000, 25000, 24000, 23000, 22000];
    final List<int> longLaps = _compileCumulativeLaps(longSplits);

    _applySwimmerTelemetry(userData, 2, 'The Negative Splitter', longLaps, shortLaps);
  }

  static void _injectSlowSteady(UserData userData) {
    // Incorporates micro-variations (natural human biological jitter) rather than a dead flat line
    final shortLaps = _compileCumulativeLaps([29800, 30200, 29900, 30000]);
    final longLaps = _compileCumulativeLaps([31000, 31200, 31000, 31100, 31000, 31200, 31100, 31000]);
    
    _applySwimmerTelemetry(userData, 3, 'Slow and Steady', longLaps, shortLaps);
  }

  static void _injectEnduranceEngine(UserData userData) {
    // ✅ Use Case 5: Struggle to find pacing rhythm in short distances, but dominates long aerobic blocks.
    // 200m short trial pace is sluggish (28s per lap = 01:52/100m pace)
    final shortLaps = _generateLinearLaps(4, 28000);

    // 400m long trial: Settles into a superior "diesel" efficiency groove (25.5s per lap = 01:42/100m pace)
    final longLaps = _generateLinearLaps(8, 25500);

    _applySwimmerTelemetry(userData, 4, 'The Endurance Engine', longLaps, shortLaps);
  }

  // --- MATHEMATICAL COERCION UTILITES ---

  static List<int> _generateLinearLaps(int numLaps, int baseLapMs) {
    return List.generate(numLaps, (i) => (i + 1) * baseLapMs);
  }

  static List<int> _compileCumulativeLaps(List<int> splits) {
    final List<int> cumulativeLaps = [];
    int total = 0;
    for (final split in splits) {
      total += split;
      cumulativeLaps.add(total);
    }
    return cumulativeLaps;
  }

  static void _applySwimmerTelemetry(
    UserData userData,
    int index,
    String name,
    List<int> longLaps,
    List<int> shortLaps,
  ) {
    userData.updateLongSwimmerState(index, SwimmerState(
      index: index,
      name: name,
      lapTimes: longLaps,
      distanceSwum: userData.distanceToSwimLong,
      status: SwimmerStatus.completed,
      currentElapsedTime: longLaps.last,
    ));
    userData.finalTimesLong[index] = longLaps.last;
    userData.isTimerRunningLong[index] = false;

    userData.updateShortSwimmerState(index, SwimmerState(
      index: index,
      name: name,
      lapTimes: shortLaps,
      distanceSwum: userData.distanceToSwimShort,
      status: SwimmerStatus.completed,
      currentElapsedTime: shortLaps.last,
    ));
    userData.finalTimesShort[index] = shortLaps.last;
    userData.isTimerRunningShort[index] = false;
  }
}