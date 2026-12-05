import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:bloc_starter/app.dart';
import 'package:bloc_starter/core/config/app_config.dart';
import 'package:bloc_starter/core/config/env_values.dart';
import 'package:bloc_starter/core/responsive/orientation_policy.dart';
import 'package:bloc_starter/core/di/injection.dart';
import 'package:bloc_starter/core/exceptions/app_bloc_observer.dart';
import 'package:bloc_starter/core/exceptions/error_handlers.dart';
import 'package:bloc_starter/core/exceptions/error_logger.dart';

/// Shared startup for every entry point.
///
/// The only thing the entry points differ in is [environment], so the wiring
/// below stays in one place — see `lib/main.dart` and its `main_*.dart`
/// siblings.
Future<void> bootstrap(AppEnvironment environment) async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();

  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Portrait on phones only; re-applied on fold / unfold by AppGuardMixin.
  await OrientationPolicy.applyForCurrentView();

  // Values come from the bundled `.env`; the environment picks which set of
  // keys is read. Both must happen before anything reads configuration.
  await EnvValues.load();
  AppConfig.initialize(environment);

  await configureDependencies();

  final errorLogger = getIt<ErrorLogger>();
  Bloc.observer = AppBlocObserver(errorLogger);
  registerErrorHandlers(errorLogger);

  runApp(const StarterApp());

  FlutterNativeSplash.remove();
}
