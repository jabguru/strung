import 'package:flutter/material.dart';

/// Eases to the new size when [child] changes size, unless the phone is set to
/// reduce motion. [AnimatedSize] can't be given a zero duration instead, as it
/// throws.
class EasedSize extends StatelessWidget {
  const EasedSize({
    required this.child,
    this.alignment = Alignment.center,
    super.key,
  });

  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      alignment: alignment,
      child: child,
    );
  }
}
