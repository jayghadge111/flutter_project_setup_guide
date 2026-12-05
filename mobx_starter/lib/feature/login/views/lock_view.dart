import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx_starter/core/di/injection.dart';
import 'package:mobx_starter/core/security/biometric_service.dart';
import 'package:mobx_starter/feature/login/controllers/auth_store.dart';
import 'package:mobx_starter/feature/login/controllers/biometric_store.dart';
import 'package:mobx_starter/feature/login/views/component/biometric_lock_panel.dart';
import 'package:mobx_starter/shared/widgets/app_dialogs.dart';

/// Shown on launch when a session exists and biometric unlock is on.
class LockView extends StatefulWidget {
  const LockView({super.key});

  @override
  State<LockView> createState() => _LockViewState();
}

class _LockViewState extends State<LockView> {
  final AuthStore _auth = getIt();
  final BiometricStore _biometric = getIt();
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
      await _auth.unlock();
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
    return Observer(
      builder: (_) => BiometricLockPanel(
        kind: _biometric.kind,
        isBusy: _busy,
        onUnlock: _unlock,
        onUsePassword: _auth.logout,
      ),
    );
  }
}
