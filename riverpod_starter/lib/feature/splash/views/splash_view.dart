import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';

/// Shown while startup checks run (security, session restore). The router
/// leaves this page as soon as the auth status is known.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: DisplayFeatureSubScreen(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.flutter_dash,
                size: 88,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(AppStrings.appName, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 32),
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
