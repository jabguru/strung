import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// The whole banner is one image, exported from Figma at 4x.
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 358.0 / 130.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.eqW(20.0)),
        child: Assets.images.promoBanner.image(
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          semanticLabel:
              'Pay, receive and do more with Strung. '
              'A simpler, faster way to manage your money.',
        ),
      ),
    );
  }
}
