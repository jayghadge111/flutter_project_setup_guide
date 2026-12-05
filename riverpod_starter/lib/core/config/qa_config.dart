import 'package:riverpod_starter/core/config/env_config.dart';
import 'package:riverpod_starter/core/config/env_values.dart';

/// QA / staging configuration, from the `QA_*` keys in `.env`.
class QaConfig extends EnvConfig {
  @override
  String get name => 'QA';

  @override
  String get apiClient => EnvValues.optional('API_CLIENT', 'MOBILE');

  @override
  String get baseUrl => EnvValues.require('QA_BASE_URL');

  @override
  Duration get connectTimeout => Duration(
    milliseconds: EnvValues.optionalInt('QA_CONNECT_TIMEOUT_MS', 20000),
  );

  @override
  Duration get receiveTimeout => Duration(
    milliseconds: EnvValues.optionalInt('QA_RECEIVE_TIMEOUT_MS', 20000),
  );

  @override
  bool get blockOnVpn => EnvValues.optionalBool('QA_BLOCK_ON_VPN', false);

  @override
  bool get enableLogging => EnvValues.optionalBool('QA_ENABLE_LOGGING', true);
}
