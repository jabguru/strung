import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/views/home_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_amount_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_method_screen.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_dots.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_pill.dart';
import 'package:strung/features/dashboard/presentation/widgets/amount_display.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:toastification/toastification.dart';

import '../../../../haptics.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;

  setUp(() {
    repository = MockDashboardRepository();
    when(repository.getBalance).thenAnswer(
      (_) async => const Right(BalanceResponseModel(balance: 5000.50)),
    );
  });

  /// Starts on Home and taps Send.
  Future<void> openSend(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = AppRouter();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => BalanceCubit(repository: repository)),
          BlocProvider(create: (_) => BalanceVisibilityCubit()),
          BlocProvider(create: (_) => SendAmountCubit()),
        ],
        child: ToastificationWrapper(
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router.config(
              deepLinkBuilder: (_) => const DeepLink([HomeRoute()]),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      await tester.tap(
        find
            .descendant(
              of: find.byType(SendAmountScreen),
              matching: find.text(digit),
            )
            .last,
      );
      await tester.pump();
    }
  }

  Future<void> tapContinue(WidgetTester tester) async {
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets('needs an amount, then asks how to send it', (tester) async {
    await openSend(tester);
    expect(find.byType(SendAmountScreen), findsOneWidget);

    await tapContinue(tester);
    expect(find.byType(SendMethodScreen), findsNothing);

    await type(tester, '1500');
    expect(find.bySemanticsLabel('₦1,500.00'), findsOneWidget);
    await tapContinue(tester);
    expect(find.byType(SendMethodScreen), findsOneWidget);

    // Sending to a bank account isn't part of the demo.
    await tester.tap(find.text('To a bank account'));
    await tester.pumpAndSettle();
    expect(find.byType(SendMethodScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('₦1,500.00'), findsOneWidget);
  });

  testWidgets('starts from zero each time', (tester) async {
    await openSend(tester);
    await type(tester, '42');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('₦0.00'), findsOneWidget);
  });

  testWidgets('stops an amount above the balance', (tester) async {
    await openSend(tester);
    final haptics = recordHaptics(tester);
    await type(tester, '5001');
    expect(haptics, List.filled(4, 'HapticFeedbackType.lightImpact'));
    await tester.pumpAndSettle();

    final amount = find.byType(AmountDisplay);
    final left = tester.getTopLeft(amount).dx;
    await tester.tap(find.text('Continue'));
    expect(haptics.last, 'HapticFeedbackType.errorNotification');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getTopLeft(amount).dx, isNot(closeTo(left, 1.0)));
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.text('Not enough balance', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(SendMethodScreen), findsNothing);
    expect(tester.getTopLeft(amount).dx, left);

    // Let the toast close so no timers are left running.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('hiding the balance also hides it on Home', (tester) async {
    await openSend(tester);
    expect(find.text('₦5,000'), findsOneWidget);

    await tester.tap(find.text('Balance:'));
    await tester.pumpAndSettle();
    expect(find.text('₦5,000'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('₦5,000'), findsNothing);
  });

  testWidgets('the balance pill eases to its new width', (tester) async {
    await openSend(tester);
    final pill = find
        .descendant(
          of: find.byType(BalancePill),
          matching: find.byType(Container),
        )
        .first;
    double width() => tester.getSize(pill).width;

    final shown = width();
    await tester.tap(find.text('Balance:'));
    final widths = [shown];
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      widths.add(width());
      if (i == 15) {
        // Halfway through, both are visible.
        expect(find.text('₦5,000'), findsOneWidget);
        expect(find.byType(BalanceDots), findsOneWidget);
        // On the same line.
        final line = tester.getCenter(find.text('Balance:')).dy;
        expect(tester.getCenter(find.text('₦5,000')).dy, closeTo(line, 1.0));
        expect(
          tester.getCenter(find.byType(BalanceDots)).dy,
          closeTo(line, 1.0),
        );
      }
    }
    final hidden = widths.last;

    expect(hidden, lessThan(shown));
    for (var i = 1; i < widths.length; i++) {
      final step = widths[i - 1] - widths[i];
      expect(step, inInclusiveRange(0.0, (shown - hidden) * 0.15));
    }
  });

  testWidgets('can retry a balance that failed to load', (tester) async {
    when(repository.getBalance)
        .thenAnswer((_) async => const Left(Failure(message: 'boom')));
    await openSend(tester);

    when(repository.getBalance).thenAnswer(
      (_) async => const Right(BalanceResponseModel(balance: 5000.50)),
    );
    await tester.tap(find.text('Balance unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('₦5,000'), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openSend(tester, size: const Size(320, 568));
    await type(tester, '1500');
    await tester.ensureVisible(find.text('Continue'));
    await tester.pumpAndSettle();
    await tapContinue(tester);

    expect(find.byType(SendMethodScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
