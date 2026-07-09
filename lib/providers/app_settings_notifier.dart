import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../models/index.dart';
import '../services/index.dart';

/// ChangeNotifier for managing app settings state
class AppSettingsNotifier extends ChangeNotifier {
  AppSettings _settings;
  final StorageService _storage;

  AppSettings get settings => _settings;

  AppSettingsNotifier(this._storage) : _settings = AppSettings();

  /// Initialize settings from storage
  Future<void> initialize() async {
    _settings = await _storage.loadSettings();
    notifyListeners();
  }

  /// Toggle service enabled/disabled
  Future<void> toggleServiceEnabled() async {
    _settings.isServiceEnabled = !_settings.isServiceEnabled;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Toggle notifications
  Future<void> toggleNotifications() async {
    _settings.notificationsEnabled = !_settings.notificationsEnabled;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Toggle warning notification at 80%
  Future<void> toggleWarningNotification() async {
    _settings.showWarningNotification = !_settings.showWarningNotification;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Set override duration
  Future<void> setOverrideDuration(int seconds) async {
    _settings.overrideDurationSeconds = seconds;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Toggle auto reset at midnight
  Future<void> toggleAutoResetAtMidnight() async {
    _settings.autoResetAtMidnight = !_settings.autoResetAtMidnight;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }
}

/// Provider for AppSettingsNotifier
final appSettingsNotifierProvider = ChangeNotifierProvider<AppSettingsNotifier>(
  create: (final context) {
    // Note: StorageService needs to be created directly here
    // since Provider doesn't support watching other providers like Riverpod
    return AppSettingsNotifier(StorageService());
  },
);
