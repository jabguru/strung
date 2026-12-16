import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:strung/global/widgets/toast.dart';
import 'package:toastification/toastification.dart';

void main() {
  late BuildContext context;

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ToastificationWrapper(
        config: appToastConfig,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (builderContext) {
              context = builderContext;
              return const Scaffold();
            },
          ),
        ),
      ),
    );
  }

  Future<void> show(
    WidgetTester tester,
    String title, {
    String? description,
    ToastType type = ToastType.error,
  }) async {
    showAppToast(context, type: type, title: title, description: description);
    await tester.pumpAndSettle();
  }

  /// Runs out the package's own timers.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the title and description, then closes', (tester) async {
    await pumpApp(tester);
    await show(tester, 'Login failed', description: 'Wrong password');
    expect(find.text('Login failed'), findsOneWidget);
    expect(find.text('Wrong password'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Login failed'), findsOneWidget);
    await finish(tester);
    expect(find.byType(AppToast), findsNothing);
  });

  testWidgets('a new one replaces the last', (tester) async {
    await pumpApp(tester);
    await show(tester, 'First');
    await show(tester, 'Second', type: ToastType.success);
    await show(tester, 'Third', type: ToastType.warning);
    expect(find.byType(AppToast), findsOneWidget);
    expect(find.text('Third'), findsOneWidget);
    await finish(tester);
  });

  final gestures = <String, Future<void> Function(WidgetTester)>{
    'a tap': (tester) => tester.tap(find.byType(GestureDetector).last),
    'a swipe up': (tester) =>
        tester.drag(find.text('Copied'), const Offset(0.0, -60.0)),
  };
  gestures.forEach((name, gesture) {
    testWidgets('goes away with $name', (tester) async {
      await pumpApp(tester);
      await show(tester, 'Copied', type: ToastType.info);
      await gesture(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AppToast), findsNothing);
      await finish(tester);
    });
  });

  testWidgets('stays with a swipe down', (tester) async {
    await pumpApp(tester);
    await show(tester, 'Copied');
    await tester.drag(find.text('Copied'), const Offset(0.0, 60.0));
    await tester.pumpAndSettle();
    expect(find.byType(AppToast), findsOneWidget);
    await finish(tester);
  });

  testWidgets('does not move with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester);
    showAppToast(context, type: ToastType.error, title: 'Copied');
    await tester.pump();
    final tops = <double>{};
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      final translations = tester.widgetList<FractionalTranslation>(
        find.ancestor(
          of: find.byType(AppToast),
          matching: find.byType(FractionalTranslation),
        ),
      );
      tops.addAll([for (final t in translations) t.translation.dy]);
    }
    expect(tops, {0.0});
    await finish(tester);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320.0, 568.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);
    await show(
      tester,
      "We couldn't confirm this transfer",
      description: 'Check your balance before trying again.',
    );
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.byType(GestureDetector).last);
    expect(rect.left, greaterThan(0.0));
    expect(rect.right, lessThan(320.0));
    await finish(tester);
  });
}
