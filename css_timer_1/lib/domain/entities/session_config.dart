import 'pool_config.dart'; // Reusing our MeasurementUnit enum

class SessionConfig {
  final int poolLength;
  final MeasurementUnit unit;
  final int distanceLong;
  final int distanceShort;

  const SessionConfig({
    this.poolLength = 25,
    this.unit = MeasurementUnit.meters,
    this.distanceLong = 400,
    this.distanceShort = 100,
  });

  /// Hard Business Validation Rules (Invariants)
  /// Enforces professional safety constraints before a session can proceed.
  bool get isValid {
    if (poolLength < 10 || poolLength > 400) return false;
    if (distanceShort <= 0 || distanceLong <= 0) return false;
    
    // The long trial must mathematically exceed the short trial
    if (distanceLong <= distanceShort) return false;
    
    // Distances must be evenly divisible by the lap length (pool length * 2)
    final lapLength = poolLength * 2;
    if (distanceLong % lapLength != 0 || distanceShort % lapLength != 0) return false;

    return true;
  }

  SessionConfig copyWith({
    int? poolLength,
    MeasurementUnit? unit,
    int? distanceLong,
    int? distanceShort,
  }) {
    return SessionConfig(
      poolLength: poolLength ?? this.poolLength,
      unit: unit ?? this.unit,
      distanceLong: distanceLong ?? this.distanceLong,
      distanceShort: distanceShort ?? this.distanceShort,
    );
  }
}
