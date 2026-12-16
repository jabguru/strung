import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/global/widgets/app_button.dart';

void main() {
  Widget build({required Color color, bool isDisabled = false}) => MaterialApp(
    home: AppButton.primary(
      text: 'Go',
      backgroundColor: color,
      isDisabled: isDisabled,
      onTap: () {},
    ),
  );

  /// What is painted right now, part way through a fade or not.
  Color painted(WidgetTester tester) => tester
      .widget<PhysicalShape>(
        find.descendant(
          of: find.byType(AppButton),
          matching: find.byType(PhysicalShape),
        ),
      )
      .color;

  testWidgets('applies a new color at once', (tester) async {
    await tester.pumpWidget(build(color: Colors.red));
    await tester.pumpWidget(build(color: Colors.blue));
    await tester.pump();
    expect(painted(tester), isSameColorAs(Colors.blue));
  });

  testWidgets('fades when it is enabled', (tester) async {
    await tester.pumpWidget(build(color: Colors.red, isDisabled: true));
    final disabled = painted(tester);

    await tester.pumpWidget(build(color: Colors.red));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(painted(tester), isNot(isSameColorAs(disabled)));
    expect(painted(tester), isNot(isSameColorAs(Colors.red)));

    await tester.pumpAndSettle();
    expect(painted(tester), isSameColorAs(Colors.red));
  });
}
