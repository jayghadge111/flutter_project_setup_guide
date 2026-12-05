import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/responsive/sizer_ext.dart';

/// Decorative panel shown beside the login form on wide screens and on the
/// other half of a foldable / dual-screen device.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppInsets.page * 1.5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.flutter_dash, size: 72, color: scheme.onPrimary),
              const SizedBox(height: 24),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 32.fs,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Flavors, theming, Dio, biometrics and adaptive layouts — '
                'ready to build on.',
                style: TextStyle(
                  color: scheme.onPrimary.withValues(alpha: 0.85),
                  fontSize: 16.fs,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
