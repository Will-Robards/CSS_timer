import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer_1/domain/usecases/calculate_css.dart';

void main() {
  group('CalculateCSS Mathematical Core Validation Matrix', () {
    test('should accurately calculate aerobic pace when supplied valid split inputs', () {
      const sut = CalculateCSS();
      final result = sut.execute(
        longDistanceMeters: 400,
        shortDistanceMeters: 100,
        longTimeMs: 360000,
        shortTimeMs: 80000,
      );

      expect(result, closeTo(93.3333, 0.0001));
    });

    test('should output zero pace cleanly if parameters violate logic invariants', () {
      const sut = CalculateCSS();
      final result = sut.execute(
        longDistanceMeters: 400,
        shortDistanceMeters: 100,
        longTimeMs: 80000, 
        shortTimeMs: 80000,
      );

      expect(result, equals(0.0));
    });
  });
}