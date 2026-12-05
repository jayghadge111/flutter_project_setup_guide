import 'package:riverpod_starter/core/config/env_config.dart';
import 'package:riverpod_starter/core/config/env_values.dart';

/// Production configuration, from the `PROD_*` keys in `.env`.
class ProdConfig extends EnvConfig {
  @override
  String get name => 'PROD';

  @override
  String get apiClient => EnvValues.optional('API_CLIENT', 'MOBILE');

  @override
  String get baseUrl => EnvValues.require('PROD_BASE_URL');

  @override
  Duration get connectTimeout => Duration(
    milliseconds: EnvValues.optionalInt('PROD_CONNECT_TIMEOUT_MS', 20000),
  );

  @override
  Duration get receiveTimeout => Duration(
    milliseconds: EnvValues.optionalInt('PROD_RECEIVE_TIMEOUT_MS', 20000),
  );

  @override
  bool get blockOnVpn => EnvValues.optionalBool('PROD_BLOCK_ON_VPN', false);

  /// Off by default in production — request bodies and tokens must not reach
  /// the device log.
  @override
  bool get enableLogging =>
      EnvValues.optionalBool('PROD_ENABLE_LOGGING', false);

  @override
  bool get isProduction => true;
}
