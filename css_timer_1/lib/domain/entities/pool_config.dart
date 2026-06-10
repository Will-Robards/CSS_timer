enum MeasurementUnit {
  meters('m'),
  yards('yd'),
  feet('ft');

  final String symbol;
  const MeasurementUnit(this.symbol);

  factory MeasurementUnit.fromString(String value) {
    switch (value.toLowerCase()) {
      case 'yards':
      case 'yd':
        return MeasurementUnit.yards;
      case 'feet':
      case 'ft':
        return MeasurementUnit.feet;
      case 'meters':
      case 'm':
      default:
        return MeasurementUnit.meters;
    }
  }
}