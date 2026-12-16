import 'package:flutter/material.dart';

/// Makes [child] tappable, and shrinks it slightly while it is pressed.
/// Without [onTap] it is just the child.
class Pressable extends StatefulWidget {
  const Pressable({required this.child, this.onTap, super.key});

  final VoidCallback? onTap;
  final Widget child;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  final _isPressed = ValueNotifier(false);

  @override
  void dispose() {
    _isPressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _isPressed.value = true,
      onTapUp: (_) => _isPressed.value = false,
      onTapCancel: () => _isPressed.value = false,
      child: PressScale(isPressed: _isPressed, child: widget.child),
    );
  }
}

/// The shrinking part of [Pressable], for widgets that already handle taps.
class PressScale extends StatefulWidget {
  const PressScale({required this.isPressed, required this.child, super.key});

  final ValueNotifier<bool> isPressed;
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 100),
          reverseDuration: const Duration(milliseconds: 150),
        )..addStatusListener((status) {
          if (status.isCompleted) _release();
        });
    _scale = _controller
        .drive(CurveTween(curve: Curves.easeOut))
        .drive(Tween(begin: 1.0, end: 0.97));
    widget.isPressed.addListener(_update);
  }

  void _update() {
    if (!widget.isPressed.value) {
      _release();
    } else if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    }
  }

  /// A quick tap finishes shrinking first, or it would hardly be seen.
  void _release() {
    if (!widget.isPressed.value && _controller.isCompleted) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    widget.isPressed.removeListener(_update);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
