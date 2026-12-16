import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';

/// A round photo, with the Strung badge for people who have an account.
class DashboardAvatar extends StatelessWidget {
  const DashboardAvatar({
    required AssetGenImage this.image,
    required this.size,
    this.showBadge = true,
    super.key,
  }) : photoUrl = null;

  /// Shows a person icon until the photo at [photoUrl] loads, or for good if
  /// there isn't one.
  const DashboardAvatar.network({
    required this.photoUrl,
    required this.size,
    this.showBadge = true,
    super.key,
  }) : image = null;

  final AssetGenImage? image;
  final String? photoUrl;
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
              child: switch (image) {
                final image? => ColoredBox(
                  color: AppColors.yellow200,
                  child: image.image(
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                ),
                null => _buildNetworkPhoto(context),
              },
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

  Widget _buildNetworkPhoto(BuildContext context) {
    final photoUrl = this.photoUrl ?? '';

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.all(size * 0.05),
            child: Assets.images.userCircle.svg(excludeFromSemantics: true),
          ),
          if (photoUrl.isNotEmpty)
            Image.network(
              photoUrl,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
              frameBuilder: (_, child, frame, wasLoadedAtOnce) =>
                  wasLoadedAtOnce
                  ? child
                  : AnimatedOpacity(
                      opacity: frame == null ? 0.0 : 1.0,
                      duration: context.motion(200),
                      child: child,
                    ),
            ),
        ],
      ),
    );
  }
}
