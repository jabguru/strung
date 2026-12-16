import 'dart:async';

import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const duration = Duration(seconds: 2);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      SplashScreen.duration,
      () => context.router.replace(const OnboardingRoute()),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: Assets.images.logo.svg(width: context.eqW(281.0), semanticsLabel: 'Strung'),
        ),
      ),
    );
  }
}
