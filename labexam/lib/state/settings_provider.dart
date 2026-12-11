import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../data/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository)
    : _themeMode = _repository.readThemeMode(),
      _userName = _repository.readUserName(),
      _notificationsEnabled = _repository.readNotificationsEnabled(),
      _weekStartsMonday = _repository.readWeekStartsMonday();

  final SettingsRepository _repository;

  ThemeMode _themeMode;
  String _userName;
  bool _notificationsEnabled;
  bool _weekStartsMonday;

  ThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get weekStartsMonday => _weekStartsMonday;

  String get displayName {
    final String trimmed = _userName.trim();
    return trimmed.isEmpty ? AppConstants.defaultUserName : trimmed;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _repository.writeThemeMode(mode);
  }

  Future<void> setUserName(String name) async {
    final String trimmed = name.trim();
    final String next = trimmed.isEmpty
        ? AppConstants.defaultUserName
        : trimmed;
    if (_userName == next) return;
    _userName = next;
    notifyListeners();
    await _repository.writeUserName(next);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    notifyListeners();
    await _repository.writeNotificationsEnabled(enabled);
  }

  Future<void> setWeekStartsMonday(bool value) async {
    if (_weekStartsMonday == value) return;
    _weekStartsMonday = value;
    notifyListeners();
    await _repository.writeWeekStartsMonday(value);
  }
}
