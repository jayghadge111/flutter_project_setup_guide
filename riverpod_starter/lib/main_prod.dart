import 'package:riverpod_starter/bootstrap.dart';
import 'package:riverpod_starter/core/config/app_config.dart';

/// Production entry point — `flutter run -t lib/main_prod.dart`.
Future<void> main() => bootstrap(AppEnvironment.prod);
