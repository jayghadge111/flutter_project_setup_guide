import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/storage/session_storage.dart';

/// The selected [ThemeMode], persisted in secure storage.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._storage) : super(ThemeMode.system);

  final SessionStorage _storage;

  Future<void> restore() async => emit(await _storage.readThemeMode());

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _storage.saveThemeMode(mode);
  }
}
