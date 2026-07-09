import 'dart:async';

/// Service for managing app timers (checking usage and countdown)
class TimerService {
  Timer? _periodicTimer;
  final Duration checkInterval;
  final Function(String packageName) onAppBlocked;
  final Function(String packageName, int remainingSeconds) onUsageUpdate;

  TimerService({
    this.checkInterval = const Duration(seconds: 1),
    required this.onAppBlocked,
    required this.onUsageUpdate,
  });

  /// Start periodic timer that checks app usage
  void start() {
    if (_periodicTimer?.isActive == true) return;

    _periodicTimer = Timer.periodic(checkInterval, (final timer) {
      // Timer tick - update occurs when native layer sends data
    });
  }

  /// Stop the periodic timer
  void stop() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  /// Check if timer is running
  bool get isRunning => _periodicTimer?.isActive == true;

  /// Dispose timer on cleanup
  void dispose() {
    stop();
  }
}
