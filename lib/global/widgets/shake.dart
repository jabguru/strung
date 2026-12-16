import 'dart:math';

import 'package:flutter/material.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// Shakes [child] from side to side when [ShakeState.shake] is called, to show
/// that something is wrong with it.
class Shake extends StatefulWidget {
  const Shake({required this.child, super.key});

  final Widget child;

  @override
  State<Shake> createState() => ShakeState();
}

class ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  static const _turns = 3;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  void shake() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final distance = context.eqW(8.0);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        // Gets smaller until it stops.
        final offset = sin(t * _turns * 2.0 * pi) * (1.0 - t) * distance;
        return Transform.translate(offset: Offset(offset, 0.0), child: child);
      },
    );
  }
}
