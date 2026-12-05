import 'package:riverpod_starter/core/config/dev_config.dart';
import 'package:riverpod_starter/core/config/env_config.dart';
import 'package:riverpod_starter/core/config/offline_config.dart';
import 'package:riverpod_starter/core/config/prod_config.dart';
import 'package:riverpod_starter/core/config/qa_config.dart';

/// The flavor an entry point (`main_*.dart`) boots with.
enum AppEnvironment { dev, qa, prod, offline }

/// Holds the active [EnvConfig] for the lifetime of the app.
class AppConfig {
  AppConfig._();

  static EnvConfig? _config;
  static AppEnvironment? _environment;

  /// Selects the flavor. Call once, after `EnvValues.load()`.
  static void initialize(AppEnvironment environment) {
    _environment = environment;
    _config = switch (environment) {
      AppEnvironment.dev => DevConfig(),
      AppEnvironment.qa => QaConfig(),
      AppEnvironment.prod => ProdConfig(),
      AppEnvironment.offline => OfflineConfig(),
    }..validate();
  }

  static EnvConfig get instance =>
      _config ??
      (throw StateError('AppConfig.initialize() must run before use.'));

  static AppEnvironment get environment =>
      _environment ??
      (throw StateError('AppConfig.initialize() must run before use.'));
}
