import 'package:sizer/sizer.dart';

/// Sizer helpers that stay sane on very large screens.
///
/// Plain Sizer units scale linearly with the screen, so `16.sp` on an
/// unfolded foldable or a 13" iPad is huge. These clamp to a range around
/// the design value. Use them for paddings and font sizes; layout structure
/// should still come from `WindowSize` / `TwoPaneLayout`.
extension ClampedSizer on num {
  /// Font size: Sizer `sp`, clamped to 90 %–130 % of the design size.
  double get fs => (toDouble().sp).clamp(this * 0.9, this * 1.3).toDouble();

  /// Width-percent, clamped to [min]..[max] logical pixels.
  double wClamp(double min, double max) =>
      (toDouble().w).clamp(min, max).toDouble();

  /// Height-percent, clamped to [min]..[max] logical pixels.
  double hClamp(double min, double max) =>
      (toDouble().h).clamp(min, max).toDouble();
}

/// Page paddings derived from the screen width.
class AppInsets {
  AppInsets._();

  /// 16 on phones, growing to 48 on large screens.
  static double get page => 5.wClamp(16, 48);
}
