import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/login_response.dart';
import 'package:strung/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:strung/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:strung/features/authentication/presentation/views/login_screen.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/views/home_screen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:strung/global/widgets/loading/loading_indicator.dart';
import 'package:strung/global/widgets/loading/loading_overlay.dart';
import 'package:strung/global/widgets/loading/loading_overlay_provider.dart';
import 'package:toastification/toastification.dart';

import '../../../../sample_user.dart';

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockAuthenticationRepository repository;
  late MockDashboardRepository dashboardRepository;

  setUp(() {
    repository = MockAuthenticationRepository();
    dashboardRepository = MockDashboardRepository();
    when(dashboardRepository.getUser)
        .thenAnswer((_) async => const Left(Failure(message: 'boom')));
  });

  Future<Either<Failure, LoginResponseModel>> anyLogin() => repository.login(
    email: any(named: 'email'),
    password: any(named: 'password'),
  );

  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = AppRouter().config(
      deepLinkBuilder: (_) => const DeepLink([LoginRoute()]),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LoadingOverlayProvider()),
          BlocProvider(create: (_) => LoginCubit(repository: repository)),
          BlocProvider(create: (_) => BalanceVisibilityCubit()),
          BlocProvider(create: (_) => SendAmountCubit()),
          // Logging in opens Home, which refreshes the user.
          BlocProvider(
            create: (_) => UserCubit(repository: dashboardRepository),
          ),
        ],
        child: ToastificationWrapper(
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
            builder: (_, child) => LoadingOverlay(child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final emailField = find.byType(TextField).first;
  final passwordField = find.byType(TextField).last;

  testWidgets('shows errors and sends nothing for invalid input', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    // Each message matches a placeholder or stands alone under its field.
    expect(find.text('Enter your email address'), findsNWidgets(2));
    expect(find.text('Enter your password'), findsNWidgets(2));

    await tester.enterText(emailField, 'ada');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(emailField, 'ada@example.com');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsNothing);

    verifyNever(anyLogin);
  });

  testWidgets('shows the loader, then opens Home on success', (tester) async {
    when(anyLogin).thenAnswer(
      (_) => Future.delayed(
        const Duration(seconds: 1),
        () =>
            Right(LoginResponseModel(token: 'test-token', user: sampleUser())),
      ),
    );
    await pumpScreen(tester);

    await tester.enterText(emailField, ' ada@example.com ');
    await tester.enterText(passwordField, 'secret');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump();
    expect(find.byType(LoadingIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(LoadingIndicator), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    // From the login response, as refreshing failed.
    expect(find.text('Hi, Jason'), findsOneWidget);
    expect(find.text('.50'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(tester.element(find.byType(HomeScreen)).router.canPop(), isFalse);
    verify(() => repository.login(email: 'ada@example.com', password: 'secret'))
        .called(1);
  });

  testWidgets('shows a toast and stays on login when it fails', (tester) async {
    when(anyLogin).thenAnswer(
      (_) async => const Left(
        Failure(title: 'Login failed', message: 'Incorrect email or password.'),
      ),
    );
    await pumpScreen(tester);

    await tester.enterText(emailField, 'ada@example.com');
    await tester.enterText(passwordField, 'wrong');
    await tester.tap(find.text('Log In'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Toasts sit in their own overlay, which finders treat as offstage.
    expect(
      find.text('Incorrect email or password.', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(LoadingIndicator), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);

    // Let the toast close so no timers are left running.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the unfinished links stay on login', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Forgot Password'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });
}
