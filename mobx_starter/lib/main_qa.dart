import 'package:mobx_starter/bootstrap.dart';
import 'package:mobx_starter/core/config/app_config.dart';

/// QA entry point — `flutter run -t lib/main_qa.dart`.
Future<void> main() => bootstrap(AppEnvironment.qa);
