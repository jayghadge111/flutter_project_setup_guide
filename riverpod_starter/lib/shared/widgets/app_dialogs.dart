import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_dimens.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/exceptions/error_mapper.dart';
import 'package:riverpod_starter/core/theme/app_colors.dart';
import 'package:riverpod_starter/shared/widgets/app_button.dart';

enum AppDialogType { error, success, warning, info, noInternet }

/// Consistent, animated dialogs.
///
/// ```dart
/// await AppDialogs.showError(context, message: 'Could not save');
/// await AppDialogs.showErrorFrom(context, error, onRetry: _load);
/// final ok = await AppDialogs.showConfirm(context, title: 'Delete?', message: '…');
/// ```
class AppDialogs {
  AppDialogs._();

  static Future<void> showError(
    BuildContext context, {
    String title = 'Something went wrong',
    required String message,
    String? details,
    VoidCallback? onRetry,
  }) => _show<void>(
    context,
    type: AppDialogType.error,
    title: title,
    message: message,
    details: details,
    primaryLabel: onRetry != null ? AppStrings.retry : AppStrings.ok,
    onPrimary: onRetry,
    secondaryLabel: onRetry != null ? AppStrings.close : null,
  );

  /// Picks title and message from any error (Dio, API, no internet, …).
  static Future<void> showErrorFrom(
    BuildContext context,
    Object error, {
    VoidCallback? onRetry,
  }) {
    if (ErrorMapper.isConnectivityError(error)) {
      return showNoInternet(context, onRetry: onRetry);
    }
    return showError(
      context,
      title: ErrorMapper.title(error),
      message: ErrorMapper.message(error),
      details: kDebugMode ? error.toString() : null,
      onRetry: onRetry,
    );
  }

  static Future<void> showNoInternet(
    BuildContext context, {
    VoidCallback? onRetry,
  }) => _show<void>(
    context,
    type: AppDialogType.noInternet,
    title: AppMessages.noInternetTitle,
    message: AppMessages.noInternet,
    primaryLabel: onRetry != null ? AppStrings.retry : AppStrings.ok,
    onPrimary: onRetry,
    secondaryLabel: onRetry != null ? AppStrings.close : null,
  );

  static Future<void> showSuccess(
    BuildContext context, {
    String title = 'Success',
    required String message,
    VoidCallback? onDone,
  }) => _show<void>(
    context,
    type: AppDialogType.success,
    title: title,
    message: message,
    primaryLabel: AppStrings.ok,
    onPrimary: onDone,
  );

  static Future<void> showInfo(
    BuildContext context, {
    required String title,
    required String message,
  }) => _show<void>(
    context,
    type: AppDialogType.info,
    title: title,
    message: message,
    primaryLabel: AppStrings.ok,
  );

  /// Returns `true` when confirmed, `false`/`null` otherwise.
  static Future<bool?> showConfirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = AppStrings.confirm,
    String cancelLabel = AppStrings.cancel,
    bool isDestructive = false,
  }) => _show<bool>(
    context,
    type: isDestructive ? AppDialogType.error : AppDialogType.warning,
    title: title,
    message: message,
    primaryLabel: confirmLabel,
    primaryResult: true,
    secondaryLabel: cancelLabel,
    secondaryResult: false,
    destructive: isDestructive,
    dismissible: true,
  );

  static Future<T?> _show<T>(
    BuildContext context, {
    required AppDialogType type,
    required String title,
    required String message,
    required String primaryLabel,
    String? details,
    VoidCallback? onPrimary,
    T? primaryResult,
    String? secondaryLabel,
    T? secondaryResult,
    bool destructive = false,
    bool dismissible = false,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: title,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      // Keeps the dialog on one side of a hinge (Surface Duo, half-open
      // foldables) instead of straddling it.
      pageBuilder: (dialogContext, _, _) => DisplayFeatureSubScreen(
        child: _AppDialog(
          type: type,
          title: title,
          message: message,
          details: details,
          primaryLabel: primaryLabel,
          destructive: destructive,
          onPrimary: () {
            Navigator.of(dialogContext).pop(primaryResult);
            onPrimary?.call();
          },
          secondaryLabel: secondaryLabel,
          onSecondary: secondaryLabel == null
              ? null
              : () => Navigator.of(dialogContext).pop(secondaryResult),
        ),
      ),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.9, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _AppDialog extends StatelessWidget {
  const _AppDialog({
    required this.type,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    required this.destructive,
    this.details,
    this.secondaryLabel,
    this.onSecondary,
  });

  final AppDialogType type;
  final String title;
  final String message;
  final String? details;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final bool destructive;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.semanticColors;
    final (IconData icon, Color accent) = switch (type) {
      AppDialogType.error => (Icons.error_outline_rounded, colors.danger),
      AppDialogType.success => (
        Icons.check_circle_outline_rounded,
        colors.success,
      ),
      AppDialogType.warning => (Icons.warning_amber_rounded, colors.warning),
      AppDialogType.info => (Icons.info_outline_rounded, colors.info),
      AppDialogType.noInternet => (Icons.wifi_off_rounded, colors.warning),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg + 4),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.lg,
                AppDimens.xl,
                AppDimens.lg,
                AppDimens.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 38, color: accent),
                  ),
                  const SizedBox(height: AppDimens.md),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  if (details != null) _Details(details: details!),
                  const SizedBox(height: AppDimens.lg),
                  AppButton(
                    label: primaryLabel,
                    onPressed: onPrimary,
                    variant: destructive
                        ? AppButtonVariant.danger
                        : AppButtonVariant.primary,
                  ),
                  if (secondaryLabel != null) ...[
                    const SizedBox(height: AppDimens.sm),
                    AppButton(
                      label: secondaryLabel!,
                      onPressed: onSecondary,
                      variant: AppButtonVariant.text,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsible technical details — only passed in debug builds.
class _Details extends StatelessWidget {
  const _Details({required this.details});

  final String details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(AppStrings.details, style: theme.textTheme.labelMedium),
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 160),
            padding: const EdgeInsets.all(AppDimens.sm),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                details,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
