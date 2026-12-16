import 'dart:ui';

import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:flutter/material.dart';

class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.page,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int count;

  /// Scroll position in pages. Fractional mid-swipe, so the dots follow the finger.
  final double page;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${page.round() + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: context.eqW(4.0),
        children: [for (var i = 0; i < count; i++) _buildDot(context, i)],
      ),
    );
  }

  Widget _buildDot(BuildContext context, int index) {
    final activeness = (1.0 - (page - index).abs()).clamp(0.0, 1.0);
    return Container(
      width: context.eqW(lerpDouble(8.0, 32.0, activeness)!),
      height: context.eqW(8.0),
      decoration: BoxDecoration(
        color: Color.lerp(inactiveColor, activeColor, activeness),
        borderRadius: BorderRadius.circular(context.eqR(8.0)),
      ),
    );
  }
}
