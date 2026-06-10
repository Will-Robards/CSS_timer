class CalculateCSS {
  const CalculateCSS();

  /// Computes the Critical Swim Speed (CSS) threshold pace in seconds per 100 meters.
  /// Formula: (LongTimeSeconds - ShortTimeSeconds) / ((LongDistance - ShortDistance) / 100)
  double execute({
    required int longTimeMs,
    required int shortTimeMs,
    required int longDistanceMeters,
    required int shortDistanceMeters,
  }) {
    if (longTimeMs <= shortTimeMs) return 0.0;
    if (longDistanceMeters <= shortDistanceMeters) return 0.0;

    final double longTimeSec = longTimeMs / 1000.0;
    final double shortTimeSec = shortTimeMs / 1000.0;

    final double timeDeltaSec = longTimeSec - shortTimeSec;
    final int distanceDeltaMeters = longDistanceMeters - shortDistanceMeters;

    return (timeDeltaSec / distanceDeltaMeters) * 100.0;
  }
}