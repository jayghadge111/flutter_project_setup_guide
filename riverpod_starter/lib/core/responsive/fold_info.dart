import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

/// A hinge or fold that splits the screen into two usable areas, e.g.
/// Surface Duo's hinge, a half-opened Galaxy Z Fold / Pixel Fold ("book"),
/// a half-opened Z Flip ("tabletop") or the iPhone Duo's inner screen.
///
/// Read with [FoldInfo.of]; `null` means one continuous screen.
class FoldInfo {
  const FoldInfo({required this.bounds, required this.isVertical});

  /// Area covered by the hinge, in global (screen) coordinates. Zero-width
  /// for folds, which have no physical gap.
  final Rect bounds;

  /// `true` → the fold runs top-to-bottom, giving left and right panes
  /// ("book" posture). `false` → it runs left-to-right, giving top and
  /// bottom panes ("tabletop" posture).
  final bool isVertical;

  static FoldInfo? of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    for (final feature in MediaQuery.displayFeaturesOf(context)) {
      if (!_separates(feature)) continue;
      final b = feature.bounds;
      final vertical = b.height >= size.height * 0.9 || b.width < b.height;
      return FoldInfo(bounds: b, isVertical: vertical);
    }
    return null;
  }

  /// A hinge always separates; a fold only while half-opened. A flat,
  /// fully open fold is one continuous screen.
  static bool _separates(DisplayFeature feature) {
    if (feature.type == DisplayFeatureType.hinge) return true;
    return feature.type == DisplayFeatureType.fold &&
        feature.state == DisplayFeatureState.postureHalfOpened;
  }
}
