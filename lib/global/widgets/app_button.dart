import 'dart:math';

import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:flutter/material.dart';

/// Four named constructors matching the documented convention:
/// `AppButton.primary()`, `.secondary()`, `.outline()`, `.danger()`.
/// Pill-shaped, matching the Figma "Button / Size=50" component. The optional
/// colors override the defaults for screens with their own palette.
class AppButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final (background, foreground, border) = switch (_type) {
      _AppButtonType.primary => (AppColors.primary, AppColors.white, null),
      _AppButtonType.secondary => (AppColors.grayLight, AppColors.primary, null),
      _AppButtonType.outline => (Colors.transparent, AppColors.primary, AppColors.primary),
      _AppButtonType.danger => (AppColors.danger, AppColors.white, null),
    };
    final resolvedBorder = borderColor ?? border;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: isDisabled ? null : onTap,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor ?? background,
          foregroundColor: foregroundColor ?? foreground,
          disabledBackgroundColor: AppColors.surfaceDisabled,
          disabledForegroundColor: AppColors.textPlaceholder,
          // Never below the 48px minimum touch target on short screens.
          minimumSize: Size.fromHeight(max(48.0, context.eqH(50.0))),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.symmetric(
            horizontal: context.eqW(24.0),
            vertical: context.eqH(9.0),
          ),
          shape: const StadiumBorder(),
          side: resolvedBorder == null ? null : BorderSide(color: resolvedBorder),
          textStyle: TextStyle(
            fontFamily: FontFamily.sora,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            height: 24.0 / 16.0,
            letterSpacing: 0.0,
          ),
          // Color changes apply immediately so callers can drive them per frame.
          animationDuration: Duration.zero,
        ),
        child: icon == null
            ? Text(text)
            // Shrinks rather than overflowing with large system text.
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    icon!,
                    HorizontalSpacing(context.eqW(8.0)),
                    Text(text),
                  ],
                ),
              ),
      ),
    );
  }
}

enum _AppButtonType { primary, secondary, outline, danger }
