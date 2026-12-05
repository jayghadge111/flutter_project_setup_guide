import 'package:riverpod_starter/core/config/env_config.dart';
import 'package:riverpod_starter/core/config/env_values.dart';

/// Development configuration, from the `DEV_*` keys in `.env`.
class DevConfig extends EnvConfig {
  @override
  String get name => 'DEV';

  @override
  String get apiClient => EnvValues.optional('API_CLIENT', 'MOBILE');

  @override
  String get baseUrl => EnvValues.require('DEV_BASE_URL');

  @override
  Duration get connectTimeout => Duration(
    milliseconds: EnvValues.optionalInt('DEV_CONNECT_TIMEOUT_MS', 20000),
  );

  @override
  Duration get receiveTimeout => Duration(
    milliseconds: EnvValues.optionalInt('DEV_RECEIVE_TIMEOUT_MS', 20000),
  );

  @override
  bool get blockOnVpn => EnvValues.optionalBool('DEV_BLOCK_ON_VPN', false);

  @override
  bool get enableLogging => EnvValues.optionalBool('DEV_ENABLE_LOGGING', true);
}
