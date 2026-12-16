import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/app/app.dart';
import 'package:strung/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:strung/features/onboarding/presentation/views/splash_screen.dart';

void main() {
  testWidgets('shows the logo, then replaces itself with onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(
      tester.element(find.byType(OnboardingScreen)).router.canPop(),
      isFalse,
    );
  });

  testWidgets('cancels its timer when removed early', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // The test framework fails on any timer still pending at the end.
    await tester.pumpWidget(const SizedBox());
  });
}
