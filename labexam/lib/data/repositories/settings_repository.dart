import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class SettingsRepository {
  SettingsRepository(this._preferences);

  static const String _themeModeKey = 'settings.theme_mode';
  static const String _userNameKey = 'settings.user_name';
  static const String _notificationsKey = 'settings.notifications_enabled';
  static const String _weekStartKey = 'settings.week_starts_monday';

  final SharedPreferences _preferences;

  ThemeMode readThemeMode() {
    final String? value = _preferences.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> writeThemeMode(ThemeMode mode) =>
      _preferences.setString(_themeModeKey, mode.name);

  String readUserName() {
    final String? value = _preferences.getString(_userNameKey)?.trim();
    return (value == null || value.isEmpty)
        ? AppConstants.defaultUserName
        : value;
  }

  Future<void> writeUserName(String name) =>
      _preferences.setString(_userNameKey, name.trim());

  bool readNotificationsEnabled() =>
      _preferences.getBool(_notificationsKey) ?? true;

  Future<void> writeNotificationsEnabled(bool enabled) =>
      _preferences.setBool(_notificationsKey, enabled);

  bool readWeekStartsMonday() =>
      _preferences.getBool(_weekStartKey) ?? true;

  Future<void> writeWeekStartsMonday(bool value) =>
      _preferences.setBool(_weekStartKey, value);
}
