import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../models/index.dart';
import '../services/index.dart';

/// ChangeNotifier for managing blocked apps state
class BlockedAppsNotifier extends ChangeNotifier {
  List<BlockedApp> _apps = [];
  final StorageService _storage;
  final PlatformChannelService _platformChannel = PlatformChannelService();

  List<BlockedApp> get apps => _apps;

  BlockedAppsNotifier(this._storage);

  /// Initialize with default or stored apps
  Future<void> initialize() async {
    _apps = await _storage.loadBlockedApps();
    await _updateNativeTrackedApps();
    notifyListeners();
  }

  /// Update native side with current tracked package names
  Future<void> _updateNativeTrackedApps() async {
    final packageNames = _apps.map((app) => app.packageName).toList();
    await _platformChannel.updateTrackedApps(packageNames);
  }

  /// Update usage time for an app
  Future<void> updateAppUsage(String packageName, int usageSeconds) async {
    final int index = _apps.indexWhere(
      (final app) => app.packageName == packageName,
    );
    if (index != -1) {
      _apps[index].currentUsageSeconds = usageSeconds;
      await _storage.updateAppUsage(packageName, usageSeconds);
      notifyListeners();
    }
  }

  /// Update the time limit for an app
  Future<void> updateAppLimit(String packageName, int limitSeconds) async {
    final int index = _apps.indexWhere(
      (final app) => app.packageName == packageName,
    );
    if (index != -1) {
      _apps[index].currentLimitSeconds = limitSeconds;
      await _storage.saveBlockedApps(_apps);
      notifyListeners();
    }
  }

  /// Toggle app monitoring enabled/disabled
  Future<void> toggleAppMonitoring(String packageName) async {
    final int index = _apps.indexWhere(
      (final app) => app.packageName == packageName,
    );
    if (index != -1) {
      _apps[index].isEnabled = !_apps[index].isEnabled;
      await _storage.saveBlockedApps(_apps);
      notifyListeners();
    }
  }

  /// Reset daily usage for all apps
  Future<void> resetDailyUsage() async {
    await _storage.resetDailyUsage();
    _apps = await _storage.loadBlockedApps();
    notifyListeners();
  }

  /// Add a new app to monitor
  Future<void> addApp(BlockedApp app) async {
    // Check if app already exists
    if (!_apps.any((a) => a.packageName == app.packageName)) {
      _apps.add(app);
      await _storage.saveBlockedApps(_apps);
      await _updateNativeTrackedApps();
      notifyListeners();
    }
  }

  /// Remove an app from monitoring
  Future<void> removeApp(String packageName) async {
    _apps.removeWhere((app) => app.packageName == packageName);
    await _storage.saveBlockedApps(_apps);
    await _updateNativeTrackedApps();
    notifyListeners();
  }

  /// Get an app by package name
  BlockedApp? getApp(String packageName) {
    try {
      return _apps.firstWhere((final app) => app.packageName == packageName);
    } catch (e) {
      return null;
    }
  }

  /// Check if any app is currently blocked
  bool get hasBlockedApp => _apps.any((final app) => app.isBlocked);
}

/// Provider for BlockedAppsNotifier
final blockedAppsNotifierProvider = ChangeNotifierProvider<BlockedAppsNotifier>(
  create: (final context) {
    // Note: StorageService needs to be created directly here
    // since Provider doesn't support watching other providers like Riverpod
    return BlockedAppsNotifier(StorageService());
  },
);
