import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/config/app_config.dart';

/// `true` → repositories use their offline (mock) implementation.
/// Starts from the flavor and can be toggled at runtime outside PROD.
class OfflineModeCubit extends Cubit<bool> {
  OfflineModeCubit() : super(AppConfig.instance.isOffline);

  void set(bool value) => emit(value);
}
