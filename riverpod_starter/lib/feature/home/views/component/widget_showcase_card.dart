import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/exceptions/api_exception.dart';
import 'package:riverpod_starter/shared/utils/global_snackbar.dart';
import 'package:riverpod_starter/shared/widgets/app_dialogs.dart';

/// Buttons that open each shared dialog / snackbar, so you can see them.
/// Delete this card once your team knows the widgets.
class WidgetShowcaseCard extends StatelessWidget {
  const WidgetShowcaseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.widgetShowcase, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.error_outline, size: 18),
                  label: const Text('Error'),
                  onPressed: () => AppDialogs.showErrorFrom(
                    context,
                    ApiException(statusCode: 500, message: 'Server error'),
                    onRetry: () => GlobalSnackbar.showInfo('Retry tapped'),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.wifi_off, size: 18),
                  label: const Text('No internet'),
                  onPressed: () => AppDialogs.showNoInternet(context),
                ),
                ActionChip(
                  avatar: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Success'),
                  onPressed: () => AppDialogs.showSuccess(
                    context,
                    message: 'Your changes have been saved.',
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.help_outline, size: 18),
                  label: const Text('Confirm'),
                  onPressed: () async {
                    final ok = await AppDialogs.showConfirm(
                      context,
                      title: 'Delete item?',
                      message: 'This cannot be undone.',
                      confirmLabel: 'Delete',
                      isDestructive: true,
                    );
                    GlobalSnackbar.showInfo('Confirmed: ${ok ?? false}');
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.notifications_none, size: 18),
                  label: const Text('Snackbar'),
                  onPressed: () => GlobalSnackbar.showSuccess('Saved!'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
