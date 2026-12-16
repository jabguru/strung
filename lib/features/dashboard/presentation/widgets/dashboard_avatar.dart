import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// A round photo, with the Strung badge for people who have an account.
class DashboardAvatar extends StatelessWidget {
  const DashboardAvatar({
    required this.image,
    required this.size,
    this.showBadge = true,
    super.key,
  });

  final AssetGenImage image;
  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final badgeSize = context.eqR(16.0);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        // The badge's white ring sits outside the photo's bounds.
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: ColoredBox(
                color: AppColors.yellow200,
                child: image.image(
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          if (showBadge)
            Positioned(
              right: 0.0,
              bottom: 0.0,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white,
                    width: 1.5,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: Assets.images.strungMark.svg(
                  width: context.eqR(11.3),
                  excludeFromSemantics: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
