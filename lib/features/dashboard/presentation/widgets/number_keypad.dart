import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// Digits and a delete key, with a decimal point if [onPoint] is given.
class NumberKeypad extends StatelessWidget {
  const NumberKeypad({
    required this.onDigit,
    required this.onDelete,
    this.onPoint,
    this.width = 329.0,
    this.keySize = 48.0,
    this.rowSpacing = 32.0,
    this.color = AppColors.white,
    this.keyColor = Colors.transparent,
    this.deleteIcon,
    super.key,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final VoidCallback? onPoint;
  final double width;
  final double keySize;
  final double rowSpacing;

  /// Of the digits and the delete arrow.
  final Color color;

  /// Behind each key.
  final Color keyColor;

  /// Points right, and is turned around. A bold arrow by default.
  final SvgGenImage? deleteIcon;

  /// Never below the 48px minimum touch target on small screens.
  double _keyDimension(BuildContext context) => max(48.0, context.eqR(keySize));

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.eqW(width),
      child: Column(
        spacing: context.eqH(rowSpacing),
        children: [
          for (final row in const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            _buildRow([for (final digit in row) _buildDigit(context, digit)]),
          _buildRow([
            if (onPoint case final onPoint?)
              _buildKey(
                context,
                label: 'Point',
                onTap: onPoint,
                child: _buildText('.'),
              )
            else
              // Keeps 0 under 8.
              SizedBox.square(dimension: _keyDimension(context)),
            _buildDigit(context, 0),
            _buildKey(
              context,
              label: 'Delete',
              onTap: onDelete,
              child: RotatedBox(
                quarterTurns: 2,
                child: (deleteIcon ?? Assets.images.keypadDelete).svg(
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildRow(List<Widget> keys) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: keys);

  Widget _buildDigit(BuildContext context, int digit) => _buildKey(
    context,
    label: '$digit',
    onTap: () => onDigit(digit),
    child: _buildText('$digit'),
  );

  Widget _buildText(String text) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.sora,
          fontSize: 24.0,
          fontWeight: FontWeight.w600,
          height: 32.0 / 24.0,
          letterSpacing: -0.4,
          color: color,
        ),
      ),
    );
  }

  Widget _buildKey(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: keyColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          customBorder: const CircleBorder(),
          splashColor: color.withValues(alpha: 0.2),
          highlightColor: color.withValues(alpha: 0.1),
          child: SizedBox.square(
            dimension: _keyDimension(context),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
