import 'package:shared_preferences/shared_preferences.dart';

class PrefsStorage {
  static const _darkModeKey = 'dark_mode_enabled';
  static const _specialtyFilterKey = 'mentor_specialty_filter';

  Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<String> getSpecialtyFilter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_specialtyFilterKey) ?? 'All';
  }

  Future<void> setSpecialtyFilter(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_specialtyFilterKey, value);
  }
}