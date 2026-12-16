import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/recipient.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/recipient_search_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/views/home_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_pin_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_recipient_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_success_screen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/loading/loading_overlay_provider.dart';
import 'package:toastification/toastification.dart';

import '../../../../haptics.dart';
import '../../../../sample_recipients.dart';
import '../../../../sample_user.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;

  Future<Either<Failure, TransactionModel>> anyTransfer() =>
      repository.transfer(
        recipientId: any(named: 'recipientId'),
        amount: any(named: 'amount'),
        pin: any(named: 'pin'),
        description: any(named: 'description'),
      );

  setUp(() {
    repository = MockDashboardRepository();
    when(repository.getUser)
        .thenAnswer((_) async => Right(sampleUser(balance: 5000.50)));
    when(() => repository.getRecipients())
        .thenAnswer((_) async => Right(sampleRecipients));
    when(() => repository.getRecipients(search: 'sam'))
        .thenAnswer((_) async => Right([sampleRecipient('Sam Hunt')]));
    when(() => repository.getRecipients(search: 'zzz'))
        .thenAnswer((_) async => const Right([]));
    when(anyTransfer).thenAnswer(
      (_) async => const Right(
        TransactionModel(
          id: '1',
          reference: 'STR-8F4D2A91',
          amount: 1500.50,
          fee: 10.0,
        ),
      ),
    );
  });

  /// Starts on the choose screen with ₦1,500.50 typed, and taps
  /// "To a Strung user".
  Future<void> openRecipients(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final amount = SendAmountCubit();
    [1, 5, 0, 0].forEach(amount.addDigit);
    amount
      ..addPoint()
      ..addDigit(5);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          RepositoryProvider<DashboardRepository>.value(value: repository),
          ChangeNotifierProvider(create: (_) => LoadingOverlayProvider()),
          BlocProvider(create: (_) => UserCubit(repository: repository)),
          BlocProvider(create: (_) => BalanceVisibilityCubit()),
          BlocProvider(create: (_) => amount),
        ],
        child: ToastificationWrapper(
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter().config(
              deepLinkBuilder: (_) => const DeepLink([
                HomeRoute(),
                SendAmountRoute(),
                SendMethodRoute(),
              ]),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('To a Strung user'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To a Strung user'));
    await tester.pumpAndSettle();
    expect(find.byType(SendRecipientScreen), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openPin(WidgetTester tester) async {
    await tap(tester, 'Shunsui Kyoraku');
    await tap(tester, 'Yes, continue');
    await tap(tester, 'Confirm and send');
    expect(find.byType(SendPinScreen), findsOneWidget);
  }

  bool canConfirm(WidgetTester tester) => !tester
      .widget<AppButton>(find.widgetWithText(AppButton, 'Confirm transfer'))
      .isDisabled;

  testWidgets('sends to someone found by searching', (tester) async {
    await openRecipients(tester);
    expect(find.text('Saved Recipients'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sam');
    await tester.pump(RecipientSearchCubit.pause);
    await tester.pumpAndSettle();
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Saved Recipients'), findsNothing);

    await tap(tester, 'Sam Hunt');
    expect(find.text('Confirm recipient'), findsOneWidget);
    await tap(tester, 'Yes, continue');
    expect(find.text('Confirm recipient'), findsNothing);
    expect(
      find.text("You're sending ₦1,500.50 to Sam Hunt", findRichText: true),
      findsOneWidget,
    );
    expect(find.text('₦1,500.50'), findsNWidgets(2));

    await tap(tester, 'Confirm and send');
    expect(
      find.text(
        'Confirm this transfer of ₦1,500.50 to Sam Hunt.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    for (final digit in ['1', '2', '3']) {
      await tap(tester, digit);
    }
    expect(canConfirm(tester), isFalse);
    await tap(tester, '4');
    expect(canConfirm(tester), isTrue);
    await tap(tester, 'Confirm transfer');

    expect(find.byType(SendSuccessScreen), findsOneWidget);
    expect(find.text('Sam Hunt'), findsOneWidget);
    // The heading and the amount.
    expect(find.text('₦1,500.50'), findsNWidgets(2));
    expect(find.text('₦10.00'), findsOneWidget);
    expect(find.text('₦1,510.50'), findsOneWidget);
    final tops = [
      for (final label in ['Transaction Ref', 'Amount', 'Fee', 'Total'])
        tester.getTopLeft(find.text(label)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('STR-8F4D2A91'), findsOneWidget);

    await tap(tester, 'Done');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SendSuccessScreen), findsNothing);
  });

  testWidgets('says when no one is found', (tester) async {
    await openRecipients(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(RecipientSearchCubit.pause);
    await tester.pumpAndSettle();
    expect(find.text('No one found'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Recent Recipients'), findsOneWidget);
  });

  testWidgets('the sheet can be gone back from', (tester) async {
    await openRecipients(tester);
    await tap(tester, 'Mathew');
    await tap(tester, 'Yes, continue');
    await tester.enterText(find.byType(TextField).last, 'Lunch');
    await tap(tester, 'Go back');
    expect(find.text('Confirm recipient'), findsOneWidget);

    // The description is kept.
    await tap(tester, 'Yes, continue');
    expect(find.text('Lunch'), findsOneWidget);
    await tap(tester, 'Go back');

    await tap(tester, 'Choose someone else');
    expect(find.text('Confirm recipient'), findsNothing);
    expect(find.byType(SendRecipientScreen), findsOneWidget);
  });

  testWidgets('the sheet eases to its new height', (tester) async {
    // The test font is twice as wide as the real one, and would wrap.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openRecipients(tester);
    await tap(tester, 'Mathew');
    final sheet = find
        .ancestor(
          of: find.text('Choose someone else'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Material &&
                widget.clipBehavior != Clip.none &&
                widget.color == AppColors.white,
          ),
        )
        .last;
    expect(sheet, findsOneWidget);
    final element = tester.element(sheet);
    double height() => (element.renderObject! as RenderBox).size.height;

    final heights = [height()];
    await tester.tap(find.text('Yes, continue'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      heights.add(height());
    }

    final total = heights.last - heights.first;
    expect(total, greaterThan(50.0));
    for (var i = 1; i < heights.length; i++) {
      expect(heights[i] - heights[i - 1], inInclusiveRange(0.0, total * 0.15));
    }
  });

  testWidgets('forgets the PIN on leaving its screen', (tester) async {
    await openRecipients(tester);
    await openPin(tester);
    for (final digit in ['1', '2', '3', '4']) {
      await tap(tester, digit);
    }
    expect(canConfirm(tester), isTrue);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(SendRecipientScreen), findsOneWidget);
    await openPin(tester);
    expect(canConfirm(tester), isFalse);
    expect(find.text('•'), findsNothing);
  });

  testWidgets('going back after sending leads Home', (tester) async {
    await openRecipients(tester);
    await openPin(tester);
    for (final digit in ['1', '2', '3', '4']) {
      await tap(tester, digit);
    }
    await tap(tester, 'Confirm transfer');
    expect(find.byType(SendSuccessScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Done works before the success animation ends', (tester) async {
    await openRecipients(tester);
    await openPin(tester);
    for (final digit in ['1', '2', '3', '4']) {
      await tap(tester, digit);
    }
    final haptics = recordHaptics(tester);
    await tester.tap(find.text('Confirm transfer'));
    // Long enough to slide in, but not for the rest to have appeared.
    await tester.pump();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(haptics, ['HapticFeedbackType.successNotification']);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(haptics, hasLength(1));
  });

  testWidgets('works with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openRecipients(tester);
    await openPin(tester);
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    // The last dot is there at once.
    expect(find.text('•'), findsNWidgets(4));
    await tap(tester, 'Confirm transfer');
    expect(find.text('STR-8F4D2A91'), findsOneWidget);
    await tap(tester, 'Done');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openRecipients(tester, size: const Size(320, 568));
    await tap(tester, 'Shunsui Kyoraku');
    await tap(tester, 'Yes, continue');

    // With the keyboard open.
    await tester.ensureVisible(find.text("What's this transfer for?"));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    await tap(tester, 'Confirm and send');
    for (final digit in ['1', '2', '3', '4']) {
      await tap(tester, digit);
    }
    await tap(tester, 'Confirm transfer');
    await tap(tester, 'Done');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  Future<void> typePin(WidgetTester tester) async {
    for (final digit in ['0', '1', '2', '3']) {
      await tap(tester, digit);
    }
  }

  testWidgets('sends the description and the PIN, then refreshes', (
    tester,
  ) async {
    await openRecipients(tester);
    await tap(tester, 'Mathew');
    await tap(tester, 'Yes, continue');
    await tester.enterText(find.byType(TextField).last, ' Lunch ${'a' * 300}');
    await tap(tester, 'Confirm and send');
    await typePin(tester);
    clearInteractions(repository);
    await tap(tester, 'Confirm transfer');

    final sent = verify(
      () => repository.transfer(
        recipientId: 'Mathew',
        amount: 1500.50,
        pin: '0123',
        description: captureAny(named: 'description'),
      ),
    )..called(1);
    final description = sent.captured.single as String;
    expect(description, startsWith('Lunch a'));
    expect(description.length, lessThanOrEqualTo(255));
    verify(repository.getUser).called(1);
  });

  final failures = <Failure, int>{
    const Failure(message: 'Incorrect PIN'): 0,
    const UnconfirmedTransferFailure(): 1,
  };
  failures.forEach((failure, refreshes) {
    testWidgets('stays on the PIN screen after "${failure.message}"', (
      tester,
    ) async {
      when(anyTransfer).thenAnswer((_) async => Left(failure));
      await openRecipients(tester);
      await openPin(tester);
      await typePin(tester);
      clearInteractions(repository);
      await tester.tap(find.text('Confirm transfer'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.byType(SendPinScreen), findsOneWidget);
      expect(find.text(failure.title ?? 'Transfer failed'), findsOneWidget);
      expect(find.text(failure.message), findsOneWidget);
      expect(find.text('•'), findsNothing);
      verify(anyTransfer).called(1);
      if (refreshes == 0) {
        verifyNever(repository.getUser);
      } else {
        verify(repository.getUser).called(refreshes);
      }
      // Lets the message close.
      await tester.pump(const Duration(seconds: 12));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('cannot be left while sending', (tester) async {
    final answer = Completer<Either<Failure, TransactionModel>>();
    when(anyTransfer).thenAnswer((_) => answer.future);
    await openRecipients(tester);
    await openPin(tester);
    await typePin(tester);
    await tap(tester, 'Confirm transfer');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(SendPinScreen), findsOneWidget);

    answer.complete(const Left(Failure(message: 'No')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(SendPinScreen), findsNothing);
  });

  testWidgets('people that fail to load can be tried again', (tester) async {
    when(() => repository.getRecipients())
        .thenAnswer((_) async => const Left(Failure()));
    await openRecipients(tester);
    expect(find.text('Saved Recipients'), findsNothing);

    when(() => repository.getRecipients())
        .thenAnswer((_) async => Right(sampleRecipients));
    await tap(tester, 'Try again');
    expect(find.text('Saved Recipients'), findsOneWidget);
    expect(find.text('Theresa Henry'), findsOneWidget);
  });

  testWidgets('nothing jumps when the people arrive', (tester) async {
    final answer = Completer<Either<Failure, List<RecipientModel>>>();
    when(() => repository.getRecipients()).thenAnswer((_) => answer.future);
    await openRecipients(tester);
    Rect title() => tester.getRect(find.text('Recent Recipients'));
    final before = title();

    answer.complete(Right(sampleRecipients));
    await tester.pumpAndSettle();
    expect(find.text('Mathew'), findsOneWidget);
    expect(title(), before);
  });
}
