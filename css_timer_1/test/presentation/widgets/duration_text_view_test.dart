import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer_1/presentation/widgets/duration_text_view.dart';
import 'package:css_timer_1/domain/usecases/format_duration.dart';

void main() {
  testWidgets('DurationTextView renders formatted duration string layout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DurationTextView(
            // FIXED: Updated parameter name from 'milliseconds' to 'durationMs'
            durationMs: 65000,
            formatter: FormatDuration(),
          ),
        ),
      ),
    );

    expect(find.text('01:05.0'), findsOneWidget);
  });
}
