import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed, fail-fast access to the bundled `.env` file.
///
/// Call [load] once in `bootstrap()` before anything reads configuration.
class EnvValues {
  EnvValues._();

  static const String fileName = '.env';

  /// Loads `.env`. A missing file is not fatal: `optional*` getters then
  /// fall back to their defaults, and `require` throws a clear error.
  static Future<void> load() async {
    try {
      await dotenv.load(fileName: fileName);
    } catch (error) {
      debugPrint('⚠️ EnvValues: could not load $fileName ($error)');
    }
  }

  static String? _read(String key) {
    if (!dotenv.isInitialized) return null;
    final value = dotenv.maybeGet(key)?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  /// Returns the value of [key] or throws if it is missing.
  static String require(String key) {
    final value = _read(key);
    if (value == null) {
      throw StateError('Missing required key "$key" in $fileName');
    }
    return value;
  }

  static String optional(String key, String fallback) => _read(key) ?? fallback;

  static String? optionalOrNull(String key) => _read(key);

  static bool optionalBool(String key, bool fallback) {
    final value = _read(key)?.toLowerCase();
    if (value == null) return fallback;
    return value == 'true' || value == '1' || value == 'yes';
  }

  static int optionalInt(String key, int fallback) =>
      int.tryParse(_read(key) ?? '') ?? fallback;
}
