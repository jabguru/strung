import 'dart:math';

import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/util/extensions/motion_extension.dart';
import 'package:strung/global/widgets/pressable.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:flutter/material.dart';

/// Four named constructors matching the documented convention:
/// `AppButton.primary()`, `.secondary()`, `.outline()`, `.danger()`.
/// Pill-shaped, matching the Figma "Button / Size=50" component. The optional
/// colors override the defaults for screens with their own palette.
class AppButton extends StatefulWidget {
  const AppButton.primary({
    required this.text,
    required this.onTap,
    this.isDisabled = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.fontSize = 16.0,
    super.key,
  }) : _type = _AppButtonType.primary;

  const AppButton.secondary({
    required this.text,
    required this.onTap,
    this.isDisabled = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.fontSize = 16.0,
    super.key,
  }) : _type = _AppButtonType.secondary;

  const AppButton.outline({
    required this.text,
    required this.onTap,
    this.isDisabled = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.fontSize = 16.0,
    super.key,
  }) : _type = _AppButtonType.outline;

  const AppButton.danger({
    required this.text,
    required this.onTap,
    this.isDisabled = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.fontSize = 16.0,
    super.key,
  }) : _type = _AppButtonType.danger;

  final String text;
  final VoidCallback onTap;
  final bool isDisabled;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double fontSize;
  final _AppButtonType _type;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  final _states = WidgetStatesController();
  final _isPressed = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _states.addListener(
      () => _isPressed.value = _states.value.contains(WidgetState.pressed),
    );
  }

  @override
  void dispose() {
    _states.dispose();
    _isPressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border) = switch (widget._type) {
      _AppButtonType.primary => (AppColors.primary, AppColors.white, null),
      _AppButtonType.secondary => (
        AppColors.grayLight,
        AppColors.primary,
        null,
      ),
      _AppButtonType.outline => (
        Colors.transparent,
        AppColors.primary,
        AppColors.primary,
      ),
      _AppButtonType.danger => (AppColors.danger, AppColors.white, null),
    };

    // Only fades between enabled and disabled.
    return TweenAnimationBuilder(
      tween: Tween(end: widget.isDisabled ? 0.0 : 1.0),
      duration: context.motion(200),
      builder: (context, enabled, _) => _buildButton(
        context,
        background: Color.lerp(
          AppColors.surfaceDisabled,
          widget.backgroundColor ?? background,
          enabled,
        )!,
        foreground: Color.lerp(
          AppColors.textPlaceholder,
          widget.foregroundColor ?? foreground,
          enabled,
        )!,
        border: widget.borderColor ?? border,
      ),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required Color background,
    required Color foreground,
    required Color? border,
  }) {
    return SizedBox(
      width: double.infinity,
      child: PressScale(
        isPressed: _isPressed,
        child: FilledButton(
          statesController: _states,
          onPressed: widget.isDisabled ? null : widget.onTap,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: background,
            disabledForegroundColor: foreground,
            // Never below the 48px minimum touch target on short screens.
            minimumSize: Size.fromHeight(max(48.0, context.eqH(50.0))),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.symmetric(
              horizontal: context.eqW(24.0),
              vertical: context.eqH(9.0),
            ),
            shape: const StadiumBorder(),
            side: border == null ? null : BorderSide(color: border),
            textStyle: TextStyle(
              fontFamily: FontFamily.sora,
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w700,
              height: 24.0 / 16.0,
              letterSpacing: 0.0,
            ),
            // Color changes apply immediately so callers can drive them per
            // frame.
            animationDuration: Duration.zero,
          ),
          child: widget.icon == null
              ? Text(widget.text)
              // Shrinks rather than overflowing with large system text.
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      widget.icon!,
                      HorizontalSpacing(context.eqW(8.0)),
                      Text(widget.text),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

enum _AppButtonType { primary, secondary, outline, danger }
