import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:jailbreak_root_detection/jailbreak_root_detection.dart';
import 'package:riverpod_starter/core/config/security_config.dart';

class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  /// Checks if the device is rooted or jailbroken.
  Future<bool> isDeviceCompromised() async {
    if (!SecurityConfig.isRootDetectionRequired) {
      return false;
    }

    try {
      if (Platform.isAndroid) {
        final bool isJailBroken =
            await JailbreakRootDetection.instance.isJailBroken;
        final bool isNotTrust =
            await JailbreakRootDetection.instance.isNotTrust;
        return isJailBroken || isNotTrust;
      } else if (Platform.isIOS) {
        final bool isJailBroken =
            await JailbreakRootDetection.instance.isJailBroken;
        return isJailBroken;
      }
    } on PlatformException {
      // If detection fails on a security-required build, assume compromised
      // for safety.
      return true;
    }
    return false;
  }

  /// Logs security events to a central store or pushes to backend.
  static Future<void> logSecurityEvent(
    String event,
    Map<String, dynamic> details,
  ) async {
    final logEntry = {
      'timestamp': DateTime.now().toIso8601String(),
      'event': event,
      'details': details,
      'platform': Platform.isAndroid ? 'android' : 'ios',
    };

    // SIEM-ready log format
    log('SECURITY_EVENT: ${jsonEncode(logEntry)}');

    if (SecurityConfig.siemEndpoint.isEmpty) return;
    try {
      // await Dio().post(SecurityConfig.siemEndpoint, data: logEntry);
    } catch (e) {
      log('Failed to push security log: $e');
    }
  }
}
