import 'dart:math';

import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/pressable.dart';
import 'package:strung/global/widgets/space.dart';

class SendMethodCard extends StatelessWidget {
  const SendMethodCard({
    required this.image,
    required this.imageCenter,
    required this.title,
    required this.subtitle,
    this.imageAngle = 0.0,
    this.onTap,
    super.key,
  });

  final AssetGenImage image;

  /// Where the 87×58 image is centered in its 48px square, which crops it.
  final Offset imageCenter;

  /// In degrees, clockwise.
  final double imageAngle;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Pressable(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.eqW(16.0),
              vertical: context.eqH(16.0),
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(context.eqR(20.0)),
            ),
            child: Row(
              children: [
                _buildImage(context),
                HorizontalSpacing(context.eqW(12.0)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textTheme.titleMedium.w700
                            .size(16.0)
                            .ls(-1.0)
                            .lh(24.0 / 16.0)
                            .c(AppColors.textPrimary),
                      ),
                      VerticalSpacing(context.eqH(2.0)),
                      Text(
                        subtitle,
                        style: context.textTheme.bodyMedium
                            .size(14.0)
                            .c(AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                HorizontalSpacing(context.eqW(12.0)),
                SizedBox.square(
                  dimension: context.eqR(20.0),
                  child: Center(
                    child: Assets.images.chevronRight.svg(
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final width = context.eqR(87.0);
    final height = context.eqR(58.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(context.eqR(12.0)),
      child: SizedBox.square(
        dimension: context.eqR(48.0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: context.eqR(imageCenter.dx) - width / 2.0,
              top: context.eqR(imageCenter.dy) - height / 2.0,
              width: width,
              height: height,
              child: Transform.rotate(
                angle: imageAngle * pi / 180.0,
                child: image.image(
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
