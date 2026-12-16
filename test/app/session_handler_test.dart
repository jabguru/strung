import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:strung/app/session_handler.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/authentication/presentation/views/login_screen.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_visibility_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';
import 'package:strung/features/dashboard/presentation/views/send_amount_screen.dart';
import 'package:strung/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:strung/global/widgets/app_back_button.dart';
import 'package:strung/global/widgets/loading/loading_overlay_provider.dart';
import 'package:auto_route/auto_route.dart';
import 'package:strung/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:strung/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:toastification/toastification.dart';

import '../sample_user.dart';

class MockNetworkProvider extends Mock implements NetworkProvider {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

void main() {
  testWidgets('an expired session leads back to Login', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final network = MockNetworkProvider();
    final users = UserCubit(repository: MockDashboardRepository())
      ..setUser(sampleUser());
    final router = AppRouter();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<NetworkProvider>.value(value: network),
          ChangeNotifierProvider(create: (_) => LoadingOverlayProvider()),
          BlocProvider(create: (_) => users),
          BlocProvider(create: (_) => BalanceVisibilityCubit()),
          BlocProvider(create: (_) => SendAmountCubit()),
          BlocProvider(
            create: (_) =>
                LoginCubit(repository: MockAuthenticationRepository()),
          ),
        ],
        child: ToastificationWrapper(
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router.config(
              deepLinkBuilder: (_) => const DeepLink([SendAmountRoute()]),
            ),
            builder: (_, child) =>
                SessionHandler(router: router, child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SendAmountScreen), findsOneWidget);

    final expire =
        verify(() => network.setSessionTimeoutCallback(captureAny()))
                .captured
                .single
            as VoidCallback;
    expire();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SendAmountScreen), findsNothing);
    expect(users.state, UserInitial());
    expect(find.text('Session expired', skipOffstage: false), findsOneWidget);

    // Let the toast close so no timers are left running.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
