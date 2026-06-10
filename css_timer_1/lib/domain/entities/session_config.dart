import 'package:css_timer_1/domain/entities/pool_config.dart'; // Using the clean absolute package gate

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

  /// Calculates the distance of one full lap (there and back)
  int get lapDistance => poolLength * 2;

  /// Generates a list of mathematically valid distances for the coach's dropdown.
  /// Generates multiples of a lap up to a professional trial limit of 1600 units.
  List<int> get validDistances {
    if (lapDistance <= 0) return [];
    final List<int> options = [];
    int current = lapDistance;
    
    while (current <= 1600) {
      options.add(current);
      current += lapDistance;
    }
    return options;
  }

  /// Structural invariant check to guarantee sanity
  bool get isValid {
    if (poolLength < 10 || poolLength > 400) return false;
    if (!validDistances.contains(distanceLong)) return false;
    if (!validDistances.contains(distanceShort)) return false;
    if (distanceLong <= distanceShort) return false;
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