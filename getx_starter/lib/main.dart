import 'package:getx_starter/bootstrap.dart';
import 'package:getx_starter/core/config/app_config.dart';

/// Default entry point (`flutter run`) — boots the DEV flavor.
/// Use `main_qa.dart`, `main_prod.dart` or `main_offline.dart` for others.
Future<void> main() => bootstrap(AppEnvironment.dev);
