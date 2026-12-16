import 'package:auto_route/auto_route.dart';
import 'package:strung/features/authentication/presentation/views/login_screen.dart';
import 'package:strung/features/dashboard/presentation/views/home_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_amount_screen.dart';
import 'package:strung/features/dashboard/presentation/views/send_method_screen.dart';
import 'package:strung/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:strung/features/onboarding/presentation/views/splash_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page|Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.adaptive();

  @override
  List<AutoRoute> get routes => [
    // ? SPLASH ROUTES
    AutoRoute(path: '/', page: SplashRoute.page, initial: true),

    // ? ONBOARDING ROUTES
    CustomRoute(
      path: '/onboarding',
      page: OnboardingRoute.page,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),

    // ? AUTHENTICATION ROUTES
    AutoRoute(path: '/login', page: LoginRoute.page),

    // ? DASHBOARD ROUTES
    AutoRoute(path: '/home', page: HomeRoute.page),
    AutoRoute(path: '/send', page: SendAmountRoute.page),
    AutoRoute(path: '/send/method', page: SendMethodRoute.page),

    // new-flutter-feature adds new AutoRoute entries here, each under its own `// ? <FEATURE> ROUTES` banner
  ];
}
