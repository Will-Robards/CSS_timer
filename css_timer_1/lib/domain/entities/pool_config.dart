enum MeasurementUnit {
  meters('m'),
  feet('ft'),
  yards('yd');

  final String symbol;
  const MeasurementUnit(this.symbol);

  static MeasurementUnit fromString(String value) {
    return MeasurementUnit.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => MeasurementUnit.meters,
    );
  }
}

class PoolConfig {
  final int length;
  final MeasurementUnit unit;

  const PoolConfig({
    required this.length,
    this.unit = MeasurementUnit.meters,
  });

  /// Business validation rule: Ensure the pool isn't absurdly small or large
  bool get isValid => length >= 10 && length <= 400;

  PoolConfig copyWith({
    int? length,
    MeasurementUnit? unit,
  }) {
    return PoolConfig(
      length: length ?? this.length,
      unit: unit ?? this.unit,
    );
  }
}
