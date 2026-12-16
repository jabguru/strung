import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/views/home_screen.dart';
import 'package:strung/features/dashboard/presentation/widgets/balance_dots.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:toastification/toastification.dart';

import '../../../../sample_user.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;

  setUp(() {
    repository = MockDashboardRepository();
    when(repository.getUser)
        .thenAnswer((_) async => Right(sampleUser(balance: 2000000.50)));
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => UserCubit(repository: repository)),
          BlocProvider(create: (_) => BalanceVisibilityCubit()),
          BlocProvider(create: (_) => SendAmountCubit()),
        ],
        child: ToastificationWrapper(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The card's balance; Spending Trend shows the same amount further down.
  final balance = find.text('.50');

  testWidgets('hides and shows the balance', (tester) async {
    await pumpScreen(tester);
    expect(balance, findsOneWidget);
    expect(find.text('₦2,000,000'), findsNWidgets(2));

    await tester.tap(find.text('Account balance'));
    await tester.pumpAndSettle();
    expect(balance, findsNothing);
    expect(find.text('₦2,000,000'), findsOneWidget);

    await tester.tap(find.text('Account balance'));
    await tester.pumpAndSettle();
    expect(balance, findsOneWidget);
  });

  testWidgets('fades between the balance and the dots', (tester) async {
    await pumpScreen(tester);
    final dots = find.byType(BalanceDots);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Account balance'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(balance, findsOneWidget);
      expect(dots, findsOneWidget);
      await tester.pumpAndSettle();
    }

    expect(balance, findsOneWidget);
    expect(dots, findsNothing);
  });

  testWidgets('can retry after the balance fails to load', (tester) async {
    when(repository.getUser)
        .thenAnswer((_) async => const Left(Failure(message: 'boom')));
    await pumpScreen(tester);
    expect(balance, findsNothing);

    when(repository.getUser)
        .thenAnswer((_) async => Right(sampleUser(balance: 2000000.50)));
    await tester.tap(find.text("Couldn't load balance. Try again"));
    await tester.pumpAndSettle();
    expect(balance, findsOneWidget);
  });

  testWidgets('keeps the top bar in place while scrolling', (tester) async {
    await pumpScreen(tester);
    final before = tester.getTopLeft(find.text('Hi, Jason'));
    final cardBefore = tester.getTopLeft(find.text('Quick Send'));

    await tester.drag(find.text('Quick Send'), const Offset(0.0, -300.0));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Hi, Jason')), before);
    expect(
      tester.getTopLeft(find.text('Quick Send')).dy,
      lessThan(cardBefore.dy),
    );
  });

  testWidgets('pulling down reloads the balance', (tester) async {
    await pumpScreen(tester);
    final reload = Completer<Either<Failure, UserModel>>();
    when(repository.getUser).thenAnswer((_) => reload.future);

    await tester.timedDrag(
      find.text('Quick Send'),
      const Offset(0.0, 250.0),
      const Duration(milliseconds: 500),
    );
    // Both the dots and the spinner keep moving until the balance arrives.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      tester.widget<BalanceDots>(find.byType(BalanceDots)).isLoading,
      isTrue,
    );
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);

    reload.complete(Right(sampleUser(balance: 1500.25)));
    await tester.pumpAndSettle();
    expect(find.text('₦1,500'), findsOneWidget);
    expect(find.text('.25'), findsOneWidget);
    expect(find.byType(CupertinoActivityIndicator), findsNothing);
    verify(repository.getUser).called(2);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('a short pull does not reload the balance', (tester) async {
    await pumpScreen(tester);

    await tester.timedDrag(
      find.text('Quick Send'),
      const Offset(0.0, 80.0),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();

    verify(repository.getUser).called(1);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('shows who is logged in', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Hi, Jason'), findsOneWidget);
    expect(find.text('@bigshark001'), findsOneWidget);
  });

  testWidgets('hides a missing account number', (tester) async {
    when(repository.getUser)
        .thenAnswer((_) async => Right(sampleUser(accountNumber: null)));
    await pumpScreen(tester);

    await tester.tap(find.text('••••••••••'));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Account number copied', skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('copies the account number', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpScreen(tester);

    await tester.tap(find.text('1234567890'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(copied, '1234567890');
    expect(
      find.text('Account number copied', skipOffstage: false),
      findsOneWidget,
    );

    // Let the toast close so no timers are left running.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('switches the spending period', (tester) async {
    await pumpScreen(tester);
    expect(find.text('₦850,000'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Week'),
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0.0, -600.0));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(find.text('₦120,000'), findsOneWidget);

    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.text('₦9,240,000'), findsOneWidget);
    expect(find.text('₦850,000'), findsNothing);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });
}
