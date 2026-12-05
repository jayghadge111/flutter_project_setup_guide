import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            Icons.lock_person_rounded,
            color: theme.colorScheme.onPrimary,
            size: 32,
          ),
        ),
        const SizedBox(height: 24),
        Text(AppStrings.loginTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          AppStrings.loginSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
