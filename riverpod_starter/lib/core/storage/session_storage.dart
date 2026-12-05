import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_starter/core/constants/storage_keys.dart';

/// Encrypted key-value storage for tokens, the signed-in user and
/// preferences (Keychain on iOS, Keystore-backed on Android).
class SessionStorage {
  SessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  // ---- Tokens ----
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: StorageKeys.accessToken, value: accessToken);
    await _storage.write(key: StorageKeys.refreshToken, value: refreshToken);
  }

  Future<String?> readAccessToken() =>
      _storage.read(key: StorageKeys.accessToken);

  Future<String?> readRefreshToken() =>
      _storage.read(key: StorageKeys.refreshToken);

  // ---- User ----
  Future<void> saveUser(Map<String, dynamic> json) =>
      _storage.write(key: StorageKeys.user, value: jsonEncode(json));

  Future<Map<String, dynamic>?> readUser() async {
    final raw = await _storage.read(key: StorageKeys.user);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Removes tokens, user and the biometric opt-in; keeps preferences such
  /// as the theme. The next user must opt in to biometrics themselves.
  Future<void> clearSession() async {
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
    await _storage.delete(key: StorageKeys.user);
    await _storage.delete(key: StorageKeys.biometricEnabled);
  }

  // ---- Biometrics ----
  Future<void> saveBiometricEnabled(bool enabled) => _storage.write(
    key: StorageKeys.biometricEnabled,
    value: enabled.toString(),
  );

  Future<bool> readBiometricEnabled() async =>
      await _storage.read(key: StorageKeys.biometricEnabled) == 'true';

  // ---- Preferences ----
  Future<void> saveThemeMode(ThemeMode mode) =>
      _storage.write(key: StorageKeys.themeMode, value: mode.name);

  Future<ThemeMode> readThemeMode() async {
    final raw = await _storage.read(key: StorageKeys.themeMode);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }
}
