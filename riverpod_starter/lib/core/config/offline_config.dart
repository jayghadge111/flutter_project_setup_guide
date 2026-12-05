import 'package:riverpod_starter/core/config/env_config.dart';
import 'package:riverpod_starter/core/config/env_values.dart';

/// Offline / mock configuration, from the `OFFLINE_*` keys in `.env`.
///
/// Unlike [DevConfig], [QaConfig] and [ProdConfig] every value has a safe
/// default, so the app still boots without a `.env` at all.
class OfflineConfig extends EnvConfig {
  static const _localhost = 'http://localhost:8080';

  @override
  String get name => 'OFFLINE';

  @override
  String get apiClient => EnvValues.optional('API_CLIENT', 'MOBILE');

  @override
  String get baseUrl => EnvValues.optional('OFFLINE_BASE_URL', _localhost);

  @override
  Duration get connectTimeout => const Duration(seconds: 10);

  @override
  Duration get receiveTimeout => const Duration(seconds: 10);

  @override
  bool get blockOnVpn => false;

  @override
  bool get isOffline => true;

  @override
  bool get enableLogging => true;
}
