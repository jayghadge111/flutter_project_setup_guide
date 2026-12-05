import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/storage/session_storage.dart';

part 'theme_store.g.dart';

/// The selected [ThemeMode], persisted in secure storage.
class ThemeStore = ThemeStoreBase with _$ThemeStore;

abstract class ThemeStoreBase with Store {
  ThemeStoreBase(this.storage);

  final SessionStorage storage;

  @observable
  ThemeMode themeMode = ThemeMode.system;

  @action
  Future<void> restore() async => themeMode = await storage.readThemeMode();

  @action
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await storage.saveThemeMode(mode);
  }
}
