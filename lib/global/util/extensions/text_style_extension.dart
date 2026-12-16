import 'package:strung/global/util/extensions/double_extension.dart';
import 'package:flutter/material.dart';

extension TextStyleX on TextStyle? {
  TextStyle? get w100 => this?.copyWith(fontWeight: FontWeight.w100);

  TextStyle? get w200 => this?.copyWith(fontWeight: FontWeight.w200);

  TextStyle? get w300 => this?.copyWith(fontWeight: FontWeight.w300);

  TextStyle? get w400 => this?.copyWith(fontWeight: FontWeight.w400);

  TextStyle? get w500 => this?.copyWith(fontWeight: FontWeight.w500);

  TextStyle? get w600 => this?.copyWith(fontWeight: FontWeight.w600);

  TextStyle? get w700 => this?.copyWith(fontWeight: FontWeight.w700);

  TextStyle? get w800 => this?.copyWith(fontWeight: FontWeight.w800);

  TextStyle? get w900 => this?.copyWith(fontWeight: FontWeight.w900);

  TextStyle? c(Color color) => this?.copyWith(color: color);

  TextStyle? ls(double spacing) =>
      this?.copyWith(letterSpacing: this?.fontSize?.percent(spacing));

  TextStyle? lh(double height) => this?.copyWith(height: height);

  TextStyle? size(double size) => this?.copyWith(fontSize: size);

  TextStyle? fontFamily(String fontFamily) =>
      this?.copyWith(fontFamily: fontFamily);

  // The reference app has a `header` getter here
  // (`this?.copyWith(fontFamily: FontFamily.escuela)`) pointing at its own
  // brand font, generated into `FontFamily` by flutter_gen from a font asset
  // declared in pubspec.yaml. Add your own once real font assets are in
  // place, e.g.:
  //   TextStyle? get header => this?.copyWith(fontFamily: FontFamily.yourFont);

  TextStyle? get underline => this?.copyWith(
    decoration: TextDecoration.underline,
    decorationColor: this?.color,
  );
}
