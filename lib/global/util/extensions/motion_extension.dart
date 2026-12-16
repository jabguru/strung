import 'package:flutter/widgets.dart';

extension MotionExtension on BuildContext {
  /// How long an animation should take, or zero when the phone is set to
  /// reduce motion.
  Duration motion(int milliseconds) => MediaQuery.disableAnimationsOf(this)
      ? Duration.zero
      : Duration(milliseconds: milliseconds);
}
