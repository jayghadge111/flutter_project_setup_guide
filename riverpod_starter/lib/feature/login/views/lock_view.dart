import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/security/biometric_service.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';
import 'package:riverpod_starter/feature/login/controllers/biometric_controller.dart';
import 'package:riverpod_starter/feature/login/views/component/biometric_lock_panel.dart';
import 'package:riverpod_starter/shared/widgets/app_dialogs.dart';

/// Shown on launch when a session exists and biometric unlock is on.
class LockView extends ConsumerStatefulWidget {
  const LockView({super.key});

  @override
  ConsumerState<LockView> createState() => _LockViewState();
}

class _LockViewState extends ConsumerState<LockView> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Prompt straight away; the button is there if the user cancels.
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).unlock();
    } on BiometricException catch (e) {
      if (mounted) {
        await AppDialogs.showError(
          context,
          title: 'Unlock failed',
          message: e.message,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BiometricLockPanel(
      kind: ref.watch(biometricControllerProvider).kind,
      isBusy: _busy,
      onUnlock: _unlock,
      onUsePassword: () => ref.read(authControllerProvider.notifier).logout(),
    );
  }
}
