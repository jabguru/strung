import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/app/app.dart';
import 'package:strung/features/onboarding/presentation/views/splash_screen.dart';

void main() {
  final emailField = find.byType(TextField).first;
  final passwordField = find.byType(TextField).last;

  Future<void> openLogin(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
  }

  bool hasFocus(WidgetTester tester, Finder field) => tester
      .state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      )
      .widget
      .focusNode
      .hasFocus;

  testWidgets('tapping empty space closes the keyboard', (tester) async {
    await openLogin(tester);
    await tester.tap(emailField);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    // Between the Log In button and the footer.
    await tester.tapAt(const Offset(195, 680));
    await tester.pump();

    expect(hasFocus(tester, emailField), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('moving between fields keeps the keyboard open', (tester) async {
    await openLogin(tester);
    await tester.tap(emailField);
    await tester.pump();

    await tester.tap(passwordField);
    await tester.pump();

    expect(hasFocus(tester, passwordField), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });
}
