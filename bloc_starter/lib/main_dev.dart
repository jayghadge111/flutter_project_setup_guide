import 'package:bloc_starter/bootstrap.dart';
import 'package:bloc_starter/core/config/app_config.dart';

/// Dev entry point — `flutter run -t lib/main_dev.dart`.
Future<void> main() => bootstrap(AppEnvironment.dev);
