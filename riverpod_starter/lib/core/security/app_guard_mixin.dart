import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/config/security_config.dart';
import 'package:riverpod_starter/core/constants/app_features.dart';
import 'package:riverpod_starter/core/responsive/orientation_policy.dart';
import 'package:screen_protector/screen_protector.dart';

/// Inactivity logout, screen protection and fold-aware orientation for the
/// root app widget.
///
/// Mix into the root `State` after [WidgetsBindingObserver], implement
/// [onInactivityTimeout], and call [resetInactivityTimer] on user
/// interaction (the app's `builder` does this with a `GestureDetector`).
mixin AppGuardMixin<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver {
  Timer? _inactivityTimer;

  /// Called when the user has been idle for
  /// [SecurityConfig.inactivityTimeout].
  void onInactivityTimeout();

  /// Only time out while someone is signed in.
  bool get shouldTrackInactivity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppFeatures.isScreenProtectionRequired) _enableScreenProtection();
    resetInactivityTimer();
  }

  /// Window size changed: fold / unfold, rotation, split screen.
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    OrientationPolicy.applyForCurrentView();
  }

  void resetInactivityTimer() {
    _inactivityTimer?.cancel();
    if (!AppFeatures.enableInactivityLogout) return;
    _inactivityTimer = Timer(SecurityConfig.inactivityTimeout, () {
      if (shouldTrackInactivity) onInactivityTimeout();
    });
  }

  Future<void> _enableScreenProtection() async {
    try {
      await ScreenProtector.preventScreenshotOn();
      await ScreenProtector.protectDataLeakageWithBlur();
      debugPrint('✅ Screen protection enabled');
    } catch (e) {
      debugPrint('❌ Error enabling screen protection: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityTimer?.cancel();
    if (AppFeatures.isScreenProtectionRequired) {
      ScreenProtector.preventScreenshotOff();
      ScreenProtector.protectDataLeakageOff();
    }
    super.dispose();
  }
}
