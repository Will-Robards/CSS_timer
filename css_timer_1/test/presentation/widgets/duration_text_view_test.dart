import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:css_timer/presentation/widgets/duration_text_view.dart';
import 'package:css_timer/domain/usecases/format_duration.dart';

void main() {
  testWidgets('DurationTextView should render formatted time inside custom borders', (WidgetTester tester) async {
    // Arrange: Establish sample time value (1 minute, 15 seconds, 50 milliseconds)
    const testDurationMs = 75050; 
    const targetBorderColor = Colors.red;

    // Act: Inflate the single visual component inside the testing harness container
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DurationTextView(
            durationMs: testDurationMs,
            borderColor: targetBorderColor,
            borderWidth: 3.0,
            formatter: FormatDuration(), // Passing the concrete pure domain policy
          ),
        ),
      ),
    );

    // Assert 1: Verify the use case formatted the timestamp accurately for the screen
    // 75050ms must convert to exactly "01:15:05" based on our domain rule
    final textFinder = find.text('01:15:05');
    expect(textFinder, findsOneWidget);

    // Assert 2: Verify the visual properties match our layout configuration
    final Container containerWidget = tester.widget<Container>(
      find.byType(Container).first,
    );
    final BoxDecoration decoration = containerWidget.decoration as BoxDecoration;
    final Border border = decoration.border as Border;

    expect(border.top.color, equals(targetBorderColor));
    expect(border.top.width, equals(3.0));
  });
}
