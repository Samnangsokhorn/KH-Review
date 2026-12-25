import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/constant/pref_keys.dart';
import 'package:travel_project/services/storage_service.dart';

class AppThemeController extends GetxController {
  static AppThemeController get find => Get.find<AppThemeController>();

  final _storageService = Get.find<StorageService>();

  ThemeMode _themeMode = .system;
  ThemeMode get themeMode => _themeMode;

  Future<AppThemeController> init() async {
    final saved = await _storageService.getString(PrefKeys.theme);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => .system,
    );
    return this;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    Get.changeThemeMode(mode);
    update();
    await _storageService.setString(PrefKeys.theme, mode.name);
  }
}
