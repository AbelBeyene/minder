import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/index.dart';

/// Service for persisting app data to local storage (SharedPreferences)
class StorageService {
  static const String _keySettings = 'scroll_blocker_settings';
  static const String _keyBlockedApps = 'scroll_blocker_apps';
  static const String _keyLastReset = 'scroll_blocker_last_reset';

  late SharedPreferences _prefs;

  /// Initialize the storage service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ===== Settings Management =====

  /// Load app settings from storage, or create defaults if not found
  Future<AppSettings> loadSettings() async {
    final String? json = _prefs.getString(_keySettings);
    if (json == null) {
      return AppSettings();
    }
    try {
      final Map<String, dynamic> data = jsonDecode(json) as Map<String, dynamic>;
      return AppSettings.fromJson(data);
    } catch (e) {
      print('Error loading settings: $e');
      return AppSettings();
    }
  }

  /// Save app settings to storage
  Future<void> saveSettings(AppSettings settings) async {
    try {
      final String json = jsonEncode(settings.toJson());
      await _prefs.setString(_keySettings, json);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  // ===== Blocked Apps Management =====

  /// Load all blocked apps from storage
  Future<List<BlockedApp>> loadBlockedApps() async {
    final String? json = _prefs.getString(_keyBlockedApps);
    if (json == null) {
      // Return default apps if none stored
      return _getDefaultBlockedApps();
    }
    try {
      final List<dynamic> data = jsonDecode(json) as List<dynamic>;
      return data
          .map((dynamic item) => BlockedApp.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading blocked apps: $e');
      return _getDefaultBlockedApps();
    }
  }

  /// Save all blocked apps to storage
  Future<void> saveBlockedApps(List<BlockedApp> apps) async {
    try {
      final String json = jsonEncode(apps.map((final app) => app.toJson()).toList());
      await _prefs.setString(_keyBlockedApps, json);
    } catch (e) {
      print('Error saving blocked apps: $e');
    }
  }

  /// Update a single blocked app's usage time
  Future<void> updateAppUsage(String packageName, int usageSeconds) async {
    final List<BlockedApp> apps = await loadBlockedApps();
    final int index = apps.indexWhere((final app) => app.packageName == packageName);
    if (index != -1) {
      apps[index].currentUsageSeconds = usageSeconds;
      await saveBlockedApps(apps);
    }
  }

  /// Reset usage time for all apps (daily reset)
  Future<void> resetDailyUsage() async {
    final List<BlockedApp> apps = await loadBlockedApps();
    for (final app in apps) {
      app.currentUsageSeconds = 0;
    }
    await saveBlockedApps(apps);
    await _prefs.setInt(_keyLastReset, DateTime.now().millisecondsSinceEpoch);
  }

  // ===== Reset Tracking =====

  /// Get last reset time in milliseconds since epoch
  int? getLastResetTime() {
    return _prefs.getInt(_keyLastReset);
  }

  /// Check if we need to reset usage today (midnight passed)
  bool shouldResetUsageToday() {
    final int? lastReset = getLastResetTime();
    if (lastReset == null) return true;

    final DateTime lastResetDate = DateTime.fromMillisecondsSinceEpoch(lastReset);
    final DateTime now = DateTime.now();

    return lastResetDate.day != now.day ||
        lastResetDate.month != now.month ||
        lastResetDate.year != now.year;
  }

  // ===== Helper Methods =====

  /// Get default list of blocked apps (Instagram, Facebook, YouTube)
  List<BlockedApp> _getDefaultBlockedApps() {
    return [
      BlockedApp(
        packageName: 'com.instagram.android',
        appName: 'Instagram',
        dailyLimitSeconds: 600,
        currentLimitSeconds: 600,
      ),
      BlockedApp(
        packageName: 'com.facebook.katana',
        appName: 'Facebook',
        dailyLimitSeconds: 600,
        currentLimitSeconds: 600,
      ),
      BlockedApp(
        packageName: 'com.google.android.youtube',
        appName: 'YouTube',
        dailyLimitSeconds: 600,
        currentLimitSeconds: 600,
      ),
    ];
  }

  /// Clear all stored data (for debugging)
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
