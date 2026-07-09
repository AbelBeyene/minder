/// Global app settings and configuration
class AppSettings {
  /// Whether the blocking service is active
  bool isServiceEnabled;

  /// Whether to show notifications
  bool notificationsEnabled;

  /// Whether to show warning notification at 80% of limit
  bool showWarningNotification;

  /// Override duration in seconds (0 = no override)
  int overrideDurationSeconds;

  /// Last reset time (timestamp in milliseconds)
  int? lastResetTime;

  /// Whether to reset usage at midnight automatically
  bool autoResetAtMidnight;

  AppSettings({
    this.isServiceEnabled = true,
    this.notificationsEnabled = true,
    this.showWarningNotification = true,
    this.overrideDurationSeconds = 0,
    this.lastResetTime,
    this.autoResetAtMidnight = true,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'isServiceEnabled': isServiceEnabled,
      'notificationsEnabled': notificationsEnabled,
      'showWarningNotification': showWarningNotification,
      'overrideDurationSeconds': overrideDurationSeconds,
      'lastResetTime': lastResetTime,
      'autoResetAtMidnight': autoResetAtMidnight,
    };
  }

  /// Create from JSON
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      isServiceEnabled: json['isServiceEnabled'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      showWarningNotification: json['showWarningNotification'] as bool? ?? true,
      overrideDurationSeconds: json['overrideDurationSeconds'] as int? ?? 0,
      lastResetTime: json['lastResetTime'] as int?,
      autoResetAtMidnight: json['autoResetAtMidnight'] as bool? ?? true,
    );
  }
}
