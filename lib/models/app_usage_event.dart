/// Represents a usage event from native layer (app opened/closed)
class AppUsageEvent {
  /// Package name of the app
  final String packageName;

  /// App name
  final String appName;

  /// Time spent in seconds in this session
  final int sessionDurationSeconds;

  /// Timestamp when event occurred
  final int timestamp;

  /// Total usage today so far
  final int totalUsageToday;

  AppUsageEvent({
    required this.packageName,
    required this.appName,
    required this.sessionDurationSeconds,
    required this.timestamp,
    required this.totalUsageToday,
  });

  /// Parse from native layer JSON
  factory AppUsageEvent.fromJson(Map<String, dynamic> json) {
    return AppUsageEvent(
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      sessionDurationSeconds: json['sessionDurationSeconds'] as int,
      timestamp: json['timestamp'] as int,
      totalUsageToday: json['totalUsageToday'] as int,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'appName': appName,
      'sessionDurationSeconds': sessionDurationSeconds,
      'timestamp': timestamp,
      'totalUsageToday': totalUsageToday,
    };
  }
}
