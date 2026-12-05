import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:riverpod_starter/core/constants/app_features.dart';

/// Locks portrait on phone-sized windows only.
///
/// Foldables change size at runtime (Z Fold, Pixel Fold, iPhone Duo), so
/// this runs at startup and again from `AppGuardMixin.didChangeMetrics`:
/// the outer screen stays portrait, the inner screen rotates freely.
class OrientationPolicy {
  OrientationPolicy._();

  static bool? _lastLocked;

  static Future<void> applyForCurrentView() async {
    final views = PlatformDispatcher.instance.views;
    if (views.isEmpty) return;
    final view = views.first;
    final logical = view.physicalSize / view.devicePixelRatio;
    final lock = AppFeatures.lockPortraitOnPhones && logical.shortestSide < 600;
    if (lock == _lastLocked || logical.isEmpty) return;
    _lastLocked = lock;
    await SystemChrome.setPreferredOrientations(
      lock ? const [DeviceOrientation.portraitUp] : const [],
    );
  }
}
