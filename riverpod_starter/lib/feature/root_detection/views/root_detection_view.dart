import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/shared/widgets/state_views.dart';

/// Dead end shown on rooted / jailbroken devices when
/// `SecurityConfig.isRootDetectionRequired` is on.
class RootDetectionView extends StatelessWidget {
  const RootDetectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: DisplayFeatureSubScreen(
          child: MessageView(
            icon: Icons.gpp_bad_outlined,
            iconColor: Theme.of(context).colorScheme.error,
            title: AppMessages.deviceCompromisedTitle,
            message: AppMessages.deviceCompromised,
            actionLabel: 'Close app',
            onAction: SystemNavigator.pop,
          ),
        ),
      ),
    );
  }
}
