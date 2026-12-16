import 'package:strung/app/app.dart';
import 'package:strung/features/authentication/presentation/views/login_screen.dart';
import 'package:strung/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:strung/features/onboarding/presentation/views/splash_screen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const OnboardingScreen()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> swipe(WidgetTester tester) async {
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
  }

  Color? background(WidgetTester tester) =>
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;

  testWidgets('swiping moves through the three slides', (tester) async {
    await pumpScreen(tester);

    final slides = [
      ('Move money\nwithout the hassle.', AppColors.primary),
      ('Your financial apps,\nconnected.', AppColors.cream),
      ('Built for business,\nready to grow.', AppColors.purple),
    ];
    for (final (index, (headline, color)) in slides.indexed) {
      if (index > 0) await swipe(tester);

      expect(find.text(headline).hitTestable(), findsOneWidget);
      expect(find.bySemanticsLabel('Page ${index + 1} of 3'), findsOneWidget);
      expect(background(tester), isSameColorAs(color));
      expect(find.text('Create Account').hitTestable(), findsOneWidget);
      expect(find.text('Log in').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('blends the background halfway through a swipe', (tester) async {
    await pumpScreen(tester);

    tester.widget<PageView>(find.byType(PageView)).controller!.jumpTo(195);
    await tester.pump();

    expect(
      background(tester),
      isSameColorAs(Color.lerp(AppColors.primary, AppColors.cream, 0.5)!),
    );
  });

  testWidgets('only Log in navigates, and back returns here', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });
}
