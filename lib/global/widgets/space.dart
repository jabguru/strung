import 'dart:math';

import 'package:flutter/material.dart';

class HorizontalSpacing extends StatelessWidget {
  const HorizontalSpacing(this.width, {super.key});
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(width: width);
}

class VerticalSpacing extends StatelessWidget {
  const VerticalSpacing(this.height, {super.key});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}

/// Design reference frame is 390×844 (iPhone 14, matching the Figma file). Every hardcoded pixel
/// value from a design file should be wrapped in `context.eqW(...)`
/// (horizontal/width dimensions), `context.eqH(...)` (vertical/height
/// dimensions), or `context.eqR(...)` (radii — uses `min` of both scales to
/// avoid over-scaling border-radius on very wide/tall screens).
double eqH(BuildContext context, double height) {
  double heightInDesign = 844.0;
  double screenHeight = MediaQuery.sizeOf(context).height;
  return (height / heightInDesign) * screenHeight;
}

double eqW(BuildContext context, double width) {
  double widthInDesign = 390.0;
  double screenWidth = MediaQuery.sizeOf(context).width;
  return (width / widthInDesign) * screenWidth;
}

double eqR(BuildContext context, double radius) {
  return min(eqW(context, radius), eqH(context, radius));
}
