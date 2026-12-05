import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/app.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/config/env_values.dart';
import 'package:riverpod_starter/core/responsive/orientation_policy.dart';
import 'package:riverpod_starter/core/exceptions/async_error_logger.dart';
import 'package:riverpod_starter/core/exceptions/error_handlers.dart';
import 'package:riverpod_starter/core/exceptions/error_logger.dart';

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
  // keys is read. Both must happen before anything reads configuration, and
  // the load needs the binding above for asset access.
  await EnvValues.load();
  AppConfig.initialize(environment);

  final container = ProviderContainer(
    observers: [AsyncErrorLogger()],
    // Fail fast — screens show a Retry button instead of silent retries.
    retry: (retryCount, error) => null,
  );

  final errorLogger = container.read(errorLoggerProvider);
  registerErrorHandlers(errorLogger);

  runApp(
    UncontrolledProviderScope(container: container, child: const StarterApp()),
  );

  FlutterNativeSplash.remove();
}
