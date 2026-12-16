import 'dart:async';

import 'package:strung/features/onboarding/presentation/views/splash_screen.dart';

/// Runs before every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Nothing is drawn on a real screen in tests, so this would never finish.
  SplashScreen.waitUntilOnScreen = () async {};
  await testMain();
}
