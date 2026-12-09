import 'package:flutter/material.dart';

import '../../../core/storage/prefs_storage.dart';

class SettingsController extends ChangeNotifier {
  final PrefsStorage _prefsStorage;

  ThemeMode _themeMode = ThemeMode.light;

  SettingsController({required PrefsStorage prefsStorage}) : _prefsStorage = prefsStorage;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Future<void> init() async {
    final dark = await _prefsStorage.isDarkMode();
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    await _prefsStorage.setDarkMode(enabled);
    notifyListeners();
  }
}