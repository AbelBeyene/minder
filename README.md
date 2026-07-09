# Scroll Blocker - Android App

A production-ready Flutter + Kotlin Android application that monitors usage of Instagram, Facebook, and YouTube, and blocks access after user-configured time limits.

## Quick Start

```bash
# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Build release APK
flutter build apk --release
```

## Overview

**Scroll Blocker** is a dual-layer architecture app:
- **Flutter UI Layer**: Dashboard, settings, block overlay
- **Native Android Layer**: Usage monitoring, app blocking enforcement

### Key Features
✅ Real-time app usage tracking
✅ Per-app configurable time limits
✅ Full-screen block overlay with override
✅ Persistent background service
✅ Dark mode support
✅ Material Design 3 UI

## Architecture

```
┌─────────────────────────────────┐
│      Flutter UI Layer            │
│  ┌─────────────┬──────────────┐  │
│  │   Screens   │  Providers   │  │
│  │ (Home,      │  (State      │  │
│  │  Settings)  │   Mgmt)      │  │
│  └──────┬──────┴──────┬───────┘  │
└─────────┼──────────────┼──────────┘
          │              │
          ▼              ▼
    ┌─────────────────────────────────┐
    │   MethodChannel Bridge           │
    │   (com.example.minder/blocker)   │
    └────────┬────────────────────────┘
             │
    ┌────────▼────────────────────────┐
    │  Native Android Layer (Kotlin)   │
    │ ┌──────────┐  ┌──────────────┐  │
    │ │Foreground│  │UsageMonitor  │  │
    │ │Service   │  │Service       │  │
    │ └──────────┘  └──────────────┘  │
    │ ┌──────────┐  ┌──────────────┐  │
    │ │Overlay   │  │Accessibility │  │
    │ │Manager   │  │Service       │  │
    │ └──────────┘  └──────────────┘  │
    └──────────────────────────────────┘
```

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/                      # Data models
│   ├── app_settings.dart
│   ├── app_usage.dart
│   ├── blocked_app.dart
│   └── index.dart
├── services/                    # Core services
│   ├── storage_service.dart     # SharedPreferences
│   ├── platform_channel_service.dart  # Native bridge
│   ├── timer_service.dart       # Usage timers
│   ├── app_integration_service.dart   # Integration
│   └── index.dart
├── providers/                   # State management (Provider)
│   ├── app_settings_notifier.dart
│   ├── blocked_apps_notifier.dart
│   ├── service_providers.dart
│   └── index.dart
└── screens/                     # UI Screens
    ├── home_screen.dart         # Dashboard
    ├── settings_screen.dart     # Configuration
    ├── blocked_overlay_screen.dart
    └── index.dart

android/app/src/main/
├── kotlin/com/example/minder/
│   ├── MainActivity.kt           # MethodChannel setup
│   ├── AppBlockerService.kt      # Foreground service
│   ├── UsageMonitoringService.kt # Usage tracking
│   ├── BlockOverlayManager.kt    # Overlay UI
│   └── AccessibilityService.kt   # App detection
└── AndroidManifest.xml           # Permissions & services
```

## Technology Stack

| Layer | Tech | Version |
|-------|------|---------|
| **UI** | Flutter | ^3.10.4 |
| **State** | Provider | ^6.0.0 |
| **Storage** | SharedPreferences | ^2.2.0 |
| **Notifications** | flutter_local_notifications | ^17.0.0 |
| **Native** | Kotlin | 1.7+ |
| **Build** | Gradle | 7.0+ |
| **Target API** | Android | 31+ |

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.0.0
  shared_preferences: ^2.2.0
  flutter_local_notifications: ^17.0.0
```

## Required Permissions

```xml
<!-- AndroidManifest.xml -->
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" />
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

## Building

### Debug
```bash
flutter run -v
```

### Release
```bash
flutter build apk --release
# Output: build/app/outputs/apk/release/app-release.apk
```

### App Bundle (Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

## Testing

See [TESTING.md](TESTING.md) for comprehensive testing guide including:
- Setup instructions
- Testing checklist
- Debugging guide
- Deployment procedures

## Implementation Details

See [IMPLEMENTATION.md](IMPLEMENTATION.md) for:
- Architecture explanation
- MethodChannel communication
- Service descriptions
- Performance considerations

## Device Requirements

- **Minimum**: Android 11 (API 30)
- **Recommended**: Android 12+ (API 31+)
- **RAM**: 2GB+
- **Storage**: 100MB+

## Getting Started on Device

1. **Install app:**
   ```bash
   flutter install
   ```

2. **Grant permissions:**
   - Settings → Apps → Special app access → Usage access
   - Settings → Apps → Special app access → Display over other apps
   - Settings → Accessibility → Enable if desired

3. **Configure limits:**
   - Open app
   - Go to Settings
   - Add apps to monitor
   - Set time limits

4. **Monitor usage:**
   - Home screen shows live usage
   - App blocks when limit reached
   - Can override temporarily if configured

## Features

### Current
✅ Track app usage per day
✅ Block apps by time limit
✅ Full-screen block overlay
✅ Override duration option
✅ Auto-reset at midnight
✅ Material Design 3 UI
✅ Dark mode support
✅ Persistent background service

### Planned
⏳ Notification for 80% usage warning
⏳ Usage statistics and graphs
⏳ Cloud backup of settings
⏳ Scheduled block times
⏳ Whitelist specific times
⏳ Multiple user profiles

## API Reference

### MethodChannel
Channel: `com.example.minder/blocker`

#### Methods (Flutter → Native)
```dart
// Start blocker service
await platform.invokeMethod('startBlocker')

// Stop blocker service
await platform.invokeMethod('stopBlocker')

// Show block overlay
await platform.invokeMethod('showOverlay', {
  'appName': 'Instagram',
  'overrideDuration': 30
})

// Hide overlay
await platform.invokeMethod('hideOverlay')

// Get usage time (milliseconds)
await platform.invokeMethod('getUsageTime', {
  'packageName': 'com.instagram.android'
})
```

#### Callbacks (Native → Flutter)
```dart
// Foreground app changed
onUsageUpdate: (data) {
  final packageName = data['packageName'];
  final usageSeconds = data['usageSeconds'];
}

// App blocked
onAppBlocked: (packageName) {
  // Show overlay
}
```

## Troubleshooting

### App won't build?
```bash
flutter clean
flutter pub get
# Check Android SDK API >= 31
```

### Usage not tracking?
- Verify "Usage access" permission granted
- Check AccessibilityService enabled
- Restart app

### Overlay not showing?
- Verify "Display over other apps" permission
- Check MethodChannel logs
- Verify native service running

See [TESTING.md](TESTING.md) for full troubleshooting guide.

## Contributing

This is a personal project. For modifications:
1. Ensure all tests pass
2. Follow Flutter style guide
3. Test on multiple Android versions
4. Update documentation

## License

Private project. All rights reserved.

## Support

For issues or questions:
1. Check [TESTING.md](TESTING.md)
2. Check [IMPLEMENTATION.md](IMPLEMENTATION.md)
3. Review logcat for native errors
4. Enable verbose logging: `flutter run -v`

## Changelog

### v1.0.0 (Initial MVP)
- ✅ App usage tracking via UsageStatsManager
- ✅ Per-app time limits
- ✅ Block overlay with override
- ✅ Settings UI
- ✅ Native Android integration
- ✅ MethodChannel communication

---

**Status**: MVP Complete - Ready for Testing
**Last Updated**: January 18, 2026


## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
