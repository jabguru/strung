import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/app/app.dart';
import 'package:strung/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:strung/features/onboarding/presentation/views/splash_screen.dart';
import 'package:strung/global/theme/colors.dart';

void main() {
  final mark = find.byType(SvgPicture).last;
  const screen = Key('screen');

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const RepaintBoundary(key: screen, child: MyApp()));
    await tester.pump();
    await tester.pump();
    // The logo is only painted once it has really been loaded.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }

  Future<Set<int>> paintedColors(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(screen),
    );
    final pixels = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!;
    });
    return {
      for (var i = 0; i < pixels!.lengthInBytes; i += 4) pixels.getUint32(i),
    };
  }

  /// [color] the way it is stored in an image: red, green, blue, alpha.
  int rgba(Color color) => (color.toARGB32() & 0xFFFFFF) << 8 | 0xFF;

  testWidgets('shows the logo, then replaces itself with onboarding', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.bySemanticsLabel('Strung'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.pump(SplashScreen.duration);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(
      tester.element(find.byType(OnboardingScreen)).router.canPop(),
      isFalse,
    );
  });

  testWidgets('has the first picture ready for onboarding', (tester) async {
    await pumpApp(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump(SplashScreen.duration);
    await tester.pump(const Duration(milliseconds: 1));
    for (
      var i = 0;
      i < 10 && find.byType(OnboardingScreen).evaluate().isEmpty;
      i++
    ) {
      await tester.pump();
    }

    // Painted on the very first frame.
    final picture = tester.widget<RawImage>(
      find
          .descendant(
            of: find.byType(OnboardingScreen),
            matching: find.byType(RawImage),
          )
          .first,
    );
    expect(picture.image, isNotNull);
  });

  testWidgets('slides in, rests, then parts', (tester) async {
    await pumpApp(tester);
    final word = find.byType(SvgPicture).first;
    expect(tester.getRect(mark).right, lessThanOrEqualTo(0.01));
    expect(tester.getRect(word), tester.getRect(mark));

    await tester.pump(const Duration(milliseconds: 900));
    final rest = tester.getRect(mark);
    expect(
      rest.center,
      offsetMoreOrLessEquals(const Offset(195, 422), epsilon: 0.01),
    );
    expect(rest.width, closeTo(281.0, 0.01));
    expect(rest.height, closeTo(58.78, 0.01));
    expect(tester.getRect(word), rest);

    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getRect(mark), rest);

    await tester.pump(const Duration(milliseconds: 350));
    // The word starts 88 into its artwork, and the mammoth's middle is at
    // 37.8 x 26.7.
    expect(tester.getRect(word).left + 88.0, greaterThanOrEqualTo(389.99));
    final grown = tester.getRect(mark);
    final scale = grown.width / rest.width;
    expect(scale, lessThan(1.1));
    expect(
      grown.topLeft + const Offset(37.8, 26.7) * scale,
      offsetMoreOrLessEquals(const Offset(195, 422), epsilon: 0.01),
    );
  });

  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(440, 956),
    Size(1024, 1366),
    Size(1366, 1024),
  ]) {
    testWidgets('fills ${size.width} x ${size.height} with green', (
      tester,
    ) async {
      await pumpApp(tester, size: size);
      expect(await paintedColors(tester), {rgba(AppColors.white)});

      // The very end of the growth, just before onboarding opens.
      await tester.pump(const Duration(milliseconds: 1849));
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(await paintedColors(tester), {rgba(AppColors.primary)});
    });
  }

  testWidgets('keeps the logo still with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester);
    final start = tester.getRect(mark);

    await tester.pump(const Duration(milliseconds: 1750));
    expect(tester.getRect(mark), start);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.pump(const Duration(milliseconds: 101));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('stops when removed early', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // The test framework fails on anything still running at the end.
    await tester.pumpWidget(const SizedBox());
  });
}
