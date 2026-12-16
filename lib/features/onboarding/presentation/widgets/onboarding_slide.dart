import 'dart:math';

import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/util/extensions/text_style_extension.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:flutter/material.dart';

class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    super.key,
    required this.image,
    required this.imageRect,
    required this.headline,
    required this.headlineColor,
  });

  final AssetGenImage image;

  /// Where the image sits inside the [_frameSize] square, in design pixels.
  /// It can extend past the square, which crops it.
  final Rect imageRect;
  final String headline;
  final Color headlineColor;

  static const _frameSize = 394.0;
  static const _frameRadius = 31.52;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: _buildIllustration(context)),
        VerticalSpacing(context.eqH(11.0)),
        Container(
          height: context.eqH(88.0),
          padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
          // Shrinks instead of wrapping onto a third line.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              headline,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge
                  ?.copyWith(fontSize: context.eqR(36.0), letterSpacing: context.eqR(-1.0))
                  .w700
                  .lh(44.0 / 36.0)
                  .c(headlineColor),
            ),
          ),
        ),
      ],
    );
  }

  /// [image] loaded at the size it is shown. Also used to load it early, which
  /// only helps when the size is the same.
  static ImageProvider illustration(
    BuildContext context,
    AssetGenImage image,
    Rect imageRect,
  ) {
    final width =
        context.eqW(imageRect.width) * MediaQuery.devicePixelRatioOf(context);
    return ResizeImage(image.provider(), width: max(1, width.round()));
  }

  Widget _buildIllustration(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = min(context.eqW(_frameSize), constraints.maxHeight);
        final scale = size / _frameSize;
        final width = imageRect.width * scale;

        // The design's square is slightly wider than the screen.
        return OverflowBox(
          alignment: Alignment.bottomCenter,
          minWidth: size,
          maxWidth: size,
          minHeight: size,
          maxHeight: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_frameRadius * scale),
            child: Stack(
              children: [
                Positioned(
                  left: imageRect.left * scale,
                  top: imageRect.top * scale,
                  width: width,
                  height: imageRect.height * scale,
                  child: Image(
                    image: illustration(context, image, imageRect),
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
