import 'package:flutter/material.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/widgets/space.dart';

/// Stands in for a list of people while it loads, at the size it will be.
class PeoplePlaceholder extends StatelessWidget {
  const PeoplePlaceholder({this.count = 3, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        spacing: context.eqH(20.0),
        children: [
          for (var i = 0; i < count; i++)
            Row(
              children: [
                PlaceholderShape(
                  width: context.eqR(40.0),
                  height: context.eqR(40.0),
                ),
                HorizontalSpacing(context.eqW(12.0)),
                // As tall as a name and a username.
                SizedBox(
                  height: 42.0 + context.eqH(2.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: context.eqH(8.0),
                    children: [
                      PlaceholderShape(
                        width: context.eqW(130.0),
                        height: context.eqH(12.0),
                      ),
                      PlaceholderShape(
                        width: context.eqW(90.0),
                        height: context.eqH(10.0),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A grey shape with round ends.
class PlaceholderShape extends StatelessWidget {
  const PlaceholderShape({
    required this.width,
    required this.height,
    super.key,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: const ShapeDecoration(
      color: AppColors.surfaceDisabled,
      shape: StadiumBorder(),
    ),
  );
}
