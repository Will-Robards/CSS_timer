import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer_1/domain/usecases/format_duration.dart';

void main() {
  const formatter = FormatDuration();

  test('formats CSS pace to hundredths of a second', () {
    expect(formatter.formatCss(65.25), '01:05.25');
  });
}
