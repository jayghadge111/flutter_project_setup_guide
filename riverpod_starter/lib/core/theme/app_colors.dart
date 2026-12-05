import 'package:flutter/material.dart';

/// Brand and semantic colors. Change [seed] to re-skin the whole app —
/// Material 3 derives the full light and dark palettes from it.
class AppColors {
  AppColors._();

  static const Color seed = Color(0xFF3D5AFE);

  // ---- Semantic (light) ----
  static const Color success = Color(0xFF1B8E4B);
  static const Color warning = Color(0xFFB26A00);
  static const Color info = Color(0xFF1565C0);
  static const Color error = Color(0xFFC62828);

  // ---- Semantic (dark) — lighter tints keep contrast on dark surfaces ----
  static const Color successDark = Color(0xFF5BD08A);
  static const Color warningDark = Color(0xFFFFB74D);
  static const Color infoDark = Color(0xFF64B5F6);
  static const Color errorDark = Color(0xFFFF8A80);
}

/// Colors Material's [ColorScheme] has no slot for, available as
/// `Theme.of(context).extension<AppSemanticColors>()!` or
/// `context.semanticColors`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.danger,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color danger;

  static const light = AppSemanticColors(
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
    danger: AppColors.error,
  );

  static const dark = AppSemanticColors(
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    info: AppColors.infoDark,
    danger: AppColors.errorDark,
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? danger,
  }) => AppSemanticColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    info: info ?? this.info,
    danger: danger ?? this.danger,
  );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension SemanticColorsX on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
