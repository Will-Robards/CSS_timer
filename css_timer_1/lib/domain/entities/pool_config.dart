enum MeasurementUnit {
  meters('m'),
  yards('yd'),
  feet('ft');

  final String symbol;
  const MeasurementUnit(this.symbol);

  /// Compact symbol representation for constrained UI elements
  String get compactSymbol {
    return switch (this) {
      MeasurementUnit.yards => 'y',
      MeasurementUnit.meters => 'm',
      MeasurementUnit.feet => 'ft',
    };
  }

  /// Returns the matching [MeasurementUnit], or `null` if unrecognized.
  static MeasurementUnit? tryFromString(String? value) {
    if (value == null) return null;
    
    switch (value.toLowerCase().trim()) {
      case 'yards':
      case 'yd':
      case 'y':
        return MeasurementUnit.yards;
      case 'feet':
      case 'ft':
      case 'f':
      case '\'':
        return MeasurementUnit.feet;
      case 'meters':
      case 'm':
        return MeasurementUnit.meters;
      default:
        return null;
    }
  }

  /// Throws an [ArgumentError] if the value cannot be parsed.
  factory MeasurementUnit.fromString(String value) {
    final unit = tryFromString(value);
    if (unit == null) {
      throw ArgumentError('Invalid measurement unit: "$value"');
    }
    return unit;
  }
}