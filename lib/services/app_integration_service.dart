import 'dart:async';

import 'package:flutter/foundation.dart';

import 'index.dart';

/// Integration service that bridges Flutter UI with native Android layer
/// Manages callbacks from native code and updates UI state accordingly
class AppIntegrationService extends ChangeNotifier {
  final StorageService storageService;
  final PlatformChannelService platformChannel;
  final TimerService timerService;

  bool _isInitialized = false;
  bool _isServiceRunning = false;

  AppIntegrationService({
    required this.storageService,
    required this.platformChannel,
    required this.timerService,
  });

  bool get isInitialized => _isInitialized;
  bool get isServiceRunning => _isServiceRunning;

  /// Initialize the integration service
  /// Starts native blocker service and sets up callbacks
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await storageService.initialize();
      _isServiceRunning = await platformChannel.startBlockerService();
      _setupNativeCallbacks();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing integration: $e');
    }
  }

  /// Set up callbacks from native layer
  void _setupNativeCallbacks() {
    platformChannel.onUsageUpdate((data) {
      _handleUsageUpdate(data);
    });

    platformChannel.onAppBlocked((packageName) {
      _handleAppBlocked(packageName);
    });

    timerService.start();
  }

  /// Handle usage update from native layer
  void _handleUsageUpdate(Map<String, dynamic> data) {
    final String packageName = data['packageName'] as String? ?? '';
    final int usageSeconds = data['usageSeconds'] as int? ?? 0;
    print('Usage: $packageName = ${usageSeconds}s');
  }

  /// Handle app blocked event from native layer
  void _handleAppBlocked(String packageName) {
    print('App blocked: $packageName');
  }

  /// Show block overlay for an app
  Future<bool> showBlockOverlay(
    String appName,
    int overrideDurationSeconds,
  ) async {
    return await platformChannel.showBlockOverlay(
      appName,
      overrideDurationSeconds,
    );
  }

  /// Hide block overlay
  Future<bool> hideBlockOverlay() async {
    return await platformChannel.hideBlockOverlay();
  }

  /// Get app usage time from native layer
  Future<int> getAppUsageTime(String packageName) async {
    final usageMillis = await platformChannel.getAppUsageTime(packageName);
    return usageMillis ~/ 1000;
  }

  /// Stop the integration service
  Future<void> stop() async {
    timerService.stop();
    await platformChannel.stopBlockerService();
    _isServiceRunning = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
