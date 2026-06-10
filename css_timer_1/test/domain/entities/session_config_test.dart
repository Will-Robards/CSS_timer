import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer_1/domain/entities/session_config.dart'; // Corrected package signature

void main() {
  group('SessionConfig Entity Domain Invariant Protocol Matrix', () {
    test('should report valid configuration when bounds are respected', () {
      const config = SessionConfig(
        poolLength: 25,
        distanceLong: 400,
        distanceShort: 100,
      );
      expect(config.isValid, isTrue);
    });

    test('should allow immutability transformation via copyWith', () {
      const config = SessionConfig(
        poolLength: 25,
        distanceLong: 400,
        distanceShort: 100,
      );
      final updated = config.copyWith(poolLength: 50);
      expect(updated.poolLength, equals(50));
    });
  });
}