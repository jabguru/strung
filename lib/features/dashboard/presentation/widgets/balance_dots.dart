import 'dart:math';

import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// Five dots in place of the balance: still while it's hidden, and bouncing in
/// a wave from left to right while it loads.
class BalanceDots extends StatefulWidget {
  const BalanceDots({this.isLoading = false, super.key});

  final bool isLoading;

  @override
  State<BalanceDots> createState() => _BalanceDotsState();
}

class _BalanceDotsState extends State<BalanceDots>
    with SingleTickerProviderStateMixin {
  static const _count = 5;

  /// How far each dot trails the one before it, as a share of the cycle.
  static const _stagger = 0.1;

  /// The share of the cycle a dot spends in the air; it rests for the others.
  static const _airTime = 0.5;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(BalanceDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimation();
  }

  void _updateAnimation() {
    final shouldAnimate =
        widget.isLoading && !MediaQuery.disableAnimationsOf(context);
    if (shouldAnimate == _controller.isAnimating) return;
    if (shouldAnimate) {
      _controller.repeat();
    } else {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// From 0 (resting) to 1 (top of the bounce).
  double _lift(int index) {
    final progress = _controller.value - index * _stagger;
    if (progress <= 0.0 || progress >= _airTime) return 0.0;
    // Squared so each dot eases off and back onto the line.
    return pow(sin(pi * progress / _airTime), 2).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final size = context.eqR(11.0);
    final height = context.eqR(12.0);

    return Semantics(
      label: widget.isLoading ? 'Loading balance' : 'Balance hidden',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: context.eqW(9.5),
          children: [
            for (var i = 0; i < _count; i++)
              Transform.translate(
                offset: Offset(0.0, -height * _lift(i)),
                child: Container(
                  width: size,
                  height: size,
                  decoration: const BoxDecoration(
                    color: AppColors.textPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
