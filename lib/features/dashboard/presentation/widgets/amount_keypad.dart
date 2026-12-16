import 'dart:math';

import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    required this.onDigit,
    required this.onPoint,
    required this.onDelete,
    super.key,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onPoint;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.eqW(329.0),
      child: Column(
        spacing: context.eqH(32.0),
        children: [
          for (final row in const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            _buildRow([for (final digit in row) _buildDigit(context, digit)]),
          _buildRow([
            _buildKey(
              context,
              label: 'Point',
              onTap: onPoint,
              child: _buildText('.'),
            ),
            _buildDigit(context, 0),
            _buildKey(
              context,
              label: 'Delete',
              onTap: onDelete,
              // The exported arrow points right.
              child: RotatedBox(
                quarterTurns: 2,
                child: Assets.images.keypadDelete.svg(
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
        style: const TextStyle(
          fontFamily: FontFamily.sora,
          fontSize: 24.0,
          fontWeight: FontWeight.w600,
          height: 32.0 / 24.0,
          letterSpacing: -0.4,
          color: AppColors.white,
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
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        splashColor: AppColors.white.withValues(alpha: 0.2),
        highlightColor: AppColors.white.withValues(alpha: 0.1),
        child: SizedBox.square(
          // Never below the 48px minimum touch target on small screens.
          dimension: max(48.0, context.eqR(48.0)),
          child: Center(child: child),
        ),
      ),
    );
  }
}
