/// Model representing a blocked/monitored application.
class BlockedApp {
  /// Unique package name (e.g., 'com.instagram.android')
  final String packageName;

  /// Human-readable app name (e.g., 'Instagram')
  final String appName;

  /// Daily time limit in seconds (default: 600 = 10 minutes)
  final int dailyLimitSeconds;

  /// Time limit in seconds that the user can set
  /// Example: 600 (10 mins), 1200 (20 mins), 1800 (30 mins)
  int currentLimitSeconds;

  /// Current usage time in seconds for today
  int currentUsageSeconds;

  /// Whether monitoring is enabled for this app
  bool isEnabled;

  BlockedApp({
    required this.packageName,
    required this.appName,
    this.dailyLimitSeconds = 600,
    this.currentLimitSeconds = 600,
    this.currentUsageSeconds = 0,
    this.isEnabled = true,
  });

  /// Check if the app has exceeded its daily limit
  bool get isBlocked => currentUsageSeconds >= currentLimitSeconds;

  /// Get remaining time in seconds before blocking
  int get remainingSeconds =>
      (currentLimitSeconds - currentUsageSeconds).clamp(0, double.infinity).toInt();

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'appName': appName,
      'dailyLimitSeconds': dailyLimitSeconds,
      'currentLimitSeconds': currentLimitSeconds,
      'currentUsageSeconds': currentUsageSeconds,
      'isEnabled': isEnabled,
    };
  }

  /// Create from JSON
  factory BlockedApp.fromJson(Map<String, dynamic> json) {
    return BlockedApp(
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      dailyLimitSeconds: json['dailyLimitSeconds'] as int? ?? 600,
      currentLimitSeconds: json['currentLimitSeconds'] as int? ?? 600,
      currentUsageSeconds: json['currentUsageSeconds'] as int? ?? 0,
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  @override
  String toString() =>
      'BlockedApp(packageName: $packageName, appName: $appName, blocked: $isBlocked)';
}
