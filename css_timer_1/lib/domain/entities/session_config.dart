import 'pool_config.dart';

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

  int get lapDistance => poolLength * 2;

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

  /// High-Level Business Policy: Snaps any arbitrary distance metric 
  /// to the closest valid lap multiple based on the current pool context.
  int _snapToClosestMultiple(int targetDistance) {
    final options = validDistances;
    if (options.isEmpty) return 0;
    if (targetDistance <= options.first) return options.first;
    if (targetDistance >= options.last) return options.last;

    // Calculate exact mathematical boundary constraints
    final int lowerMultiple = (targetDistance ~/ lapDistance) * lapDistance;
    final int upperMultiple = lowerMultiple + lapDistance;

    final int distanceToLower = targetDistance - lowerMultiple;
    final int distanceToUpper = upperMultiple - targetDistance;

    // Nearest neighbour resolution rule (Snap up or down)
    return distanceToLower <= distanceToUpper ? lowerMultiple : upperMultiple;
  }

  /// Structural Mutation Gate: Re-evaluates entire configuration context 
  /// when the physical environment updates, snapping existing selections.
  SessionConfig updatePoolLength(int newPoolLength) {
    // Instantiate a temporary config context to calculate new lap intervals
    final temporaryConfig = copyWith(poolLength: newPoolLength);
    
    int snappedShort = temporaryConfig._snapToClosestMultiple(distanceShort);
    int snappedLong = temporaryConfig._snapToClosestMultiple(distanceLong);

    // Enforce invariant safety: Long distance must strictly exceed short distance
    if (snappedLong <= snappedShort) {
      final validOptions = temporaryConfig.validDistances;
      final shortIndex = validOptions.indexOf(snappedShort);
      
      if (shortIndex != -1 && shortIndex + 1 < validOptions.length) {
        snappedLong = validOptions[shortIndex + 1];
      } else {
        snappedLong = snappedShort + temporaryConfig.lapDistance;
      }
    }

    return temporaryConfig.copyWith(
      distanceShort: snappedShort,
      distanceLong: snappedLong,
    );
  }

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
