class CalculateCSS {
  const CalculateCSS();

  /// Computes CSS velocity in seconds per 100 metres.
  /// Returns null if inputs are mathematically invalid or incomplete.
  double? execute({
    required int longTimeMs,
    required int shortTimeMs,
    required int longDistanceMeters,
    required int shortDistanceMeters,
  }) {
    if (longTimeMs <= 0 || shortTimeMs <= 0 || longDistanceMeters <= 0 || shortDistanceMeters <= 0) {
      return null;
    }
    
    final distanceDifference = longDistanceMeters - shortDistanceMeters;
    if (distanceDifference <= 0) return null;

    final timeDifferenceSeconds = (longTimeMs - shortTimeMs) / 1000.0;
    final secondsPerMeter = timeDifferenceSeconds / distanceDifference;
    
    return secondsPerMeter * 100.0;
  }
}
