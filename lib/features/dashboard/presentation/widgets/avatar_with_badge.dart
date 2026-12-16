import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// A 40px picture with a 16px badge, in a 2px white ring, at its bottom right.
class AvatarWithBadge extends StatelessWidget {
  const AvatarWithBadge({
    required this.badge,
    required this.child,
    this.badgeTop = 24.0,
    super.key,
  });

  /// Someone's bank account: no photo, and the bank as the badge.
  const AvatarWithBadge.bank({this.badgeTop = 24.0, super.key})
    : badge = const _BankBadge(),
      child = const _NoPhoto();

  final Widget badge;
  final Widget child;

  /// Where the badge starts. Above 24 it hangs below the picture.
  final double badgeTop;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: context.eqR(22.0),
          top: context.eqR(badgeTop - 2.0),
          child: Container(
            width: context.eqR(20.0),
            height: context.eqR(20.0),
            padding: EdgeInsets.all(context.eqR(2.0)),
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: badge,
          ),
        ),
      ],
    );
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: context.eqR(40.0),
      child: Center(
        child: Assets.images.userCircle.svg(
          width: context.eqR(35.83),
          height: context.eqR(35.83),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// Shows only the middle of the bank's picture, as in the design.
class _BankBadge extends StatelessWidget {
  const _BankBadge();

  @override
  Widget build(BuildContext context) {
    final imageSize = context.eqR(42.1);

    return ClipOval(
      child: OverflowBox(
        maxWidth: imageSize,
        maxHeight: imageSize,
        child: Assets.images.bank.image(
          width: imageSize,
          height: imageSize,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
