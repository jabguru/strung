import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';

/// The round back button at the top of a screen.
class AppBackButton extends StatelessWidget {
  const AppBackButton({this.backgroundColor = AppColors.white, super.key});

  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      onPressed: () => context.router.maybePop(),
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        fixedSize: Size.square(context.eqR(40.0)),
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      // The exported arrow points up.
      icon: RotatedBox(
        quarterTurns: 3,
        child: Assets.images.arrowBack.svg(excludeFromSemantics: true),
      ),
    );
  }
}
