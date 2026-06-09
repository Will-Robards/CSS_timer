import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer/domain/entities/session_config.dart';

void main() {
  test('should snap existing distance selections to closest valid multiple when pool length alters', () {
    // Arrange: Initial pool length 25m (Lap = 50m). Long target is 400m. Short target is 100m.
    const initialConfig = SessionConfig(poolLength: 25, distanceLong: 400, distanceShort: 100);

    // Act: Coach changes pool length to 33m (Lap = 66m).
    // Expected Snapping Assessment:
    // Short: 100 is between 66 (diff 34) and 132 (diff 32) -> Should round UP to 132.
    // Long: 400 is between 396 (diff 4) and 462 (diff 62) -> Should round DOWN to 396.
    final updatedConfig = initialConfig.updatePoolLength(33);

    // Assert
    expect(updatedConfig.poolLength, equals(33));
    expect(updatedConfig.distanceShort, equals(132));
    expect(updatedConfig.distanceLong, equals(396));
    expect(updatedConfig.isValid, isTrue);
  });
}
