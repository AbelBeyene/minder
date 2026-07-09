import 'dart:async';

import 'package:flutter/services.dart';

/// Service for communication with native Android code via MethodChannel
class PlatformChannelService {
  static const platform = MethodChannel('com.example.minder/blocker');
  Function(Map<String, dynamic>)? _usageUpdateCallback;
  Function(String packageName)? _appBlockedCallback;

  void _ensureHandlerRegistered() {
    platform.setMethodCallHandler((final call) async {
      switch (call.method) {
        case 'onUsageUpdate':
          final Map<String, dynamic> data = Map<String, dynamic>.from(
            call.arguments as Map<dynamic, dynamic>,
          );
          _usageUpdateCallback?.call(data);
          break;
        case 'onAppBlocked':
          final String packageName = call.arguments as String;
          _appBlockedCallback?.call(packageName);
          break;
      }
      return null;
    });
  }

  /// Start the native app blocker service
  /// Returns true if successfully started
  Future<bool> startBlockerService() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('startBlocker') ?? false;
      return result;
    } on PlatformException catch (e) {
      print('Failed to start blocker service: ${e.message}');
      return false;
    }
  }

  /// Stop the native app blocker service
  Future<bool> stopBlockerService() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('stopBlocker') ?? false;
      return result;
    } on PlatformException catch (e) {
      print('Failed to stop blocker service: ${e.message}');
      return false;
    }
  }

  /// Show block overlay for an app
  Future<bool> showBlockOverlay(
    String appName,
    int overrideDurationSeconds,
  ) async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('showOverlay', {
            'appName': appName,
            'overrideDuration': overrideDurationSeconds,
          }) ??
          false;
      return result;
    } on PlatformException catch (e) {
      print('Failed to show overlay: ${e.message}');
      return false;
    }
  }

  /// Hide block overlay
  Future<bool> hideBlockOverlay() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('hideOverlay') ?? false;
      return result;
    } on PlatformException catch (e) {
      print('Failed to hide overlay: ${e.message}');
      return false;
    }
  }

  /// Get app usage time in milliseconds
  Future<int> getAppUsageTime(String packageName) async {
    try {
      final int result =
          await platform.invokeMethod<int>('getUsageTime', {
            'packageName': packageName,
          }) ??
          0;
      return result;
    } on PlatformException catch (e) {
      print('Failed to get usage time: ${e.message}');
      return 0;
    }
  }

  /// Register a listener for app usage updates from native layer
  /// Callback is triggered when app usage is updated
  void onUsageUpdate(Function(Map<String, dynamic>) callback) {
    _usageUpdateCallback = callback;
    _ensureHandlerRegistered();
  }

  /// Register listener for app blocked event
  void onAppBlocked(Function(String packageName) callback) {
    _appBlockedCallback = callback;
    _ensureHandlerRegistered();
  }

  /// Get list of installed apps from device
  /// Returns list of maps with 'packageName' and 'appName' keys
  Future<List<Map<String, String>>> getInstalledApps() async {
    try {
      final List<dynamic> result = await platform.invokeMethod(
        'getInstalledApps',
      );
      return result.map((app) => Map<String, String>.from(app)).toList();
    } on PlatformException catch (e) {
      print('Error getting installed apps: ${e.message}');
      return [];
    }
  }

  /// Update the list of tracked apps on native side for monitoring
  Future<bool> updateTrackedApps(List<String> packageNames) async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('updateTrackedApps', {
            'packages': packageNames,
          }) ??
          false;
      return result;
    } on PlatformException catch (e) {
      print('Error updating tracked apps: ${e.message}');
      return false;
    }
  }
}
