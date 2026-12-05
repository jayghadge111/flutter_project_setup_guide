import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/constants/app_messages.dart';
import 'package:bloc_starter/core/security/biometric_service.dart';
import 'package:bloc_starter/feature/login/controllers/auth_cubit.dart';
import 'package:bloc_starter/shared/utils/global_snackbar.dart';

class BiometricSettings extends Equatable {
  const BiometricSettings({
    this.available = false,
    this.enabled = false,
    this.kind = BiometricKind.none,
  });

  final bool available;
  final bool enabled;
  final BiometricKind kind;

  @override
  List<Object?> get props => [available, enabled, kind];
}

/// Device support and the user's biometric opt-in, for the settings toggle
/// and the lock screen icon. Re-reads on every auth change (logout clears
/// the opt-in).
class BiometricCubit extends Cubit<BiometricSettings> {
  BiometricCubit({required this._service, required AuthCubit authCubit})
    : super(const BiometricSettings()) {
    _authSubscription = authCubit.stream
        .map((s) => s.status)
        .distinct()
        .listen((_) => refresh());
  }

  final BiometricService _service;
  late final StreamSubscription<Object?> _authSubscription;

  Future<void> refresh() async {
    final available = await _service.isAvailable();
    final kind = await _service.primaryKind();
    final enabled = available && await _service.isEnabled();
    if (!isClosed) {
      emit(
        BiometricSettings(available: available, enabled: enabled, kind: kind),
      );
    }
  }

  Future<void> setEnabled(bool value) async {
    try {
      final enabled = await _service.setEnabled(value);
      emit(
        BiometricSettings(
          available: state.available,
          enabled: enabled,
          kind: state.kind,
        ),
      );
      if (enabled == value) {
        GlobalSnackbar.showSuccess(
          value ? AppMessages.biometricEnabled : AppMessages.biometricDisabled,
        );
      }
    } on BiometricException catch (e) {
      GlobalSnackbar.showError(e.message);
    }
  }

  @override
  Future<void> close() {
    _authSubscription.cancel();
    return super.close();
  }
}
