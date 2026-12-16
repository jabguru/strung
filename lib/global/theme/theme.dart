import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const _sora = TextStyle(fontFamily: FontFamily.sora);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      // Figtree for body text, Sora for headings.
      fontFamily: FontFamily.figtree,
      textTheme: const TextTheme(
        displayLarge: _sora,
        displayMedium: _sora,
        displaySmall: _sora,
        headlineLarge: _sora,
        headlineMedium: _sora,
        headlineSmall: _sora,
        titleLarge: _sora,
        titleMedium: _sora,
        titleSmall: _sora,
        bodyMedium: TextStyle(height: 20.0 / 14.0, letterSpacing: 0.0),
      ),
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.black,
        elevation: 0,
      ),
    );
  }
}
