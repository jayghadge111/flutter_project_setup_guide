import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_starter/core/storage/session_storage.dart';

/// The selected [ThemeMode], persisted in secure storage.
class ThemeController extends GetxController {
  ThemeController(this._storage);

  final SessionStorage _storage;
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    _storage.readThemeMode().then((mode) => themeMode.value = mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await _storage.saveThemeMode(mode);
  }
}
