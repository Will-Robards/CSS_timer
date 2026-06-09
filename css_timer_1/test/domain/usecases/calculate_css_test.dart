import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer/domain/usecases/calculate_css.dart';

void main() {
  late CalculateCSS sut; // System Under Test

  setUp(() {
    sut = const CalculateCSS();
  });

  test('should accurately calculate CSS pace per 100m', () {
    // Arrange: 400m in 6 mins (360,000ms), 100m in 1 min 20s (80,000ms)
    // Formula: (360 - 80) / (400 - 100) = 280 / 300 = 0.9333 seconds per meter
    // Per 100m = 93.33 seconds -> 1 minute and 33.33 seconds
    const longTime = 360000;
    const shortTime = 80000;
    const longDistance = 400;
    const shortDistance = 100;

    // Act
    final result = sut.execute(
      longTimeMs: longTime,
      shortTimeMs: shortTime,
      longDistanceMeters: longDistance,
      shortDistanceMeters: shortDistance,
    );

    // Assert
    expect(result, closeTo(93.33, 0.01));
  });

  test('should return null if distance inputs are mathematically impossible', () {
    final result = sut.execute(
      longTimeMs: 100000,
      shortTimeMs: 50000,
      longDistanceMeters: 200,
      shortDistanceMeters: 200, // Same distance creates division by zero risk
    );

    expect(result, isNull);
  });
}
