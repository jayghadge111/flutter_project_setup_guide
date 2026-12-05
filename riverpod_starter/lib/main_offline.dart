import 'package:riverpod_starter/bootstrap.dart';
import 'package:riverpod_starter/core/config/app_config.dart';

/// Offline / mock entry point — `flutter run -t lib/main_offline.dart`.
Future<void> main() => bootstrap(AppEnvironment.offline);
