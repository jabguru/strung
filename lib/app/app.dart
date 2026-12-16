import 'package:flutter/material.dart';
import 'package:strung/app/app_providers.dart';
import 'package:strung/app/session_handler.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/theme.dart';
import 'package:strung/global/widgets/loading/loading_overlay.dart';
import 'package:strung/global/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: ToastificationWrapper(
        config: appToastConfig,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: _appRouter.config(),
          builder: (context, child) => SessionHandler(
            router: _appRouter,
            child: LoadingOverlay(
              // Tapping any empty space closes the keyboard, on every screen.
              child: GestureDetector(
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                excludeFromSemantics: true,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
