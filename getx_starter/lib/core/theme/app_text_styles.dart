import 'package:flutter/material.dart';

/// Typography tweaks on top of the Material 3 type scale.
/// To use a custom font, add it to `pubspec.yaml` and set [fontFamily].
class AppTextStyles {
  AppTextStyles._();

  static const String? fontFamily = null;

  static TextTheme textTheme(TextTheme base) => base.copyWith(
    headlineMedium: base.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: base.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
  );
}
