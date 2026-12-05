import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/security/biometric_service.dart';
import 'package:bloc_starter/feature/login/controllers/auth_cubit.dart';
import 'package:bloc_starter/feature/login/controllers/biometric_cubit.dart';
import 'package:bloc_starter/feature/login/views/component/biometric_lock_panel.dart';
import 'package:bloc_starter/shared/widgets/app_dialogs.dart';

/// Shown on launch when a session exists and biometric unlock is on.
class LockView extends StatefulWidget {
  const LockView({super.key});

  @override
  State<LockView> createState() => _LockViewState();
}

class _LockViewState extends State<LockView> {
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
      await context.read<AuthCubit>().unlock();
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
      kind: context.watch<BiometricCubit>().state.kind,
      isBusy: _busy,
      onUnlock: _unlock,
      onUsePassword: () => context.read<AuthCubit>().logout(),
    );
  }
}
