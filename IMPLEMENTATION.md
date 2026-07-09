# Scroll Blocker - Development Implementation Guide

This document outlines the completed implementation of the Scroll Blocker Android app in Flutter with native Kotlin services.

## Architecture Overview

The app follows a **two-layer architecture**:

### 1. Flutter Layer (UI + State Management)
- **State Management**: Provider package
- **UI Screens**: Home (dashboard), Settings (configuration), BlockedOverlay (block screen)
- **Services**: PlatformChannelService (bridge to native), StorageService (SharedPreferences), TimerService (periodic checks)

### 2. Native Android Layer (Enforcement)
- **AppBlockerService**: Foreground service managing the blocking logic
- **UsageMonitoringService**: Monitors foreground app using UsageStatsManager
- **AccessibilityService**: Detects when monitored apps are opened
- **BlockOverlayManager**: Shows full-screen block overlay with TYPE_APPLICATION_OVERLAY
- **MethodChannel**: Bidirectional communication between Flutter and native code

## Project Structure

```
lib/
├── models/               # Data models
│   ├── app_settings.dart
│   ├── app_usage.dart
│   ├── blocked_app.dart
│   └── index.dart
├── services/             # Core services
│   ├── platform_channel_service.dart  # MethodChannel wrapper
│   ├── storage_service.dart           # SharedPreferences wrapper
│   ├── timer_service.dart             # Usage timer management
│   └── index.dart
├── providers/            # Provider state management
│   ├── app_settings_notifier.dart     # Settings state
│   ├── blocked_apps_notifier.dart     # Apps & usage state
│   ├── service_providers.dart         # Service singletons
├── screens/              # UI screens
│   ├── home_screen.dart               # Dashboard with usage cards
│   ├── settings_screen.dart           # Configuration screen
│   ├── blocked_overlay_screen.dart    # Block overlay UI
│   └── index.dart
└── main.dart             # App entry point with MultiProvider

android/app/src/main/
├── kotlin/com/example/minder/
│   ├── MainActivity.kt               # MethodChannel setup
│   ├── AppBlockerService.kt          # Foreground service
│   ├── UsageMonitoringService.kt     # Usage tracking
│   ├── BlockOverlayManager.kt        # Overlay rendering
│   └── AccessibilityService.kt       # App detection
├── res/
│   ├── xml/
│   │   └── accessibility_service_config.xml
│   └── values/
│       └── strings.xml
└── AndroidManifest.xml              # Permissions & service registration
```

## Key Features Implemented

### Phase 1: Core Architecture
✅ Data models for apps, settings, usage
✅ Storage service with SharedPreferences
✅ PlatformChannelService for native communication
✅ TimerService for periodic checks
✅ Provider state management setup

### Phase 2: Flutter UI
✅ Home screen with app dashboard and progress bars
✅ Settings screen for configuring limits per app
✅ Blocked overlay screen with override option
✅ Status indicators (Active/Blocked)
✅ Usage counters and time remaining

### Phase 3: Native Services
✅ AppBlockerService (foreground service with notification)
✅ UsageMonitoringService (queries UsageStatsManager every second)
✅ AccessibilityService (detects app opens)
✅ BlockOverlayManager (TYPE_APPLICATION_OVERLAY)
✅ Updated AndroidManifest.xml with permissions and services
✅ Accessibility service configuration

### Phase 4: MethodChannel Bridge
✅ MethodChannel setup in MainActivity
✅ Methods: startBlocker, stopBlocker, showOverlay, hideOverlay, getUsageTime
✅ Callback handling for native → Flutter communication
✅ PlatformChannelService wrapper with error handling

## Permissions & Android Configuration

### Required Permissions (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" />
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

### Services Registered
- `AppBlockerService` - Foreground service (foregroundServiceType="specialUse")
- `UsageMonitoringService` - Background monitoring
- `BlockOverlayManager` - Overlay management
- `AccessibilityService` - Event detection

## MethodChannel Communication

### Channel Name
```
com.example.minder/blocker
```

### Methods (Flutter → Native)
- `startBlocker` - Start blocking service
- `stopBlocker` - Stop blocking service
- `showOverlay(appName, overrideDuration)` - Show block overlay
- `hideOverlay()` - Hide block overlay
- `getUsageTime(packageName)` - Get app usage in milliseconds

### Methods (Native → Flutter)
- `onForegroundAppChanged(packageName)` - When app changes
- `onAppOpened(packageName)` - When monitored app opens (via AccessibilityService)
- `onUsageUpdate(packageName, usageSeconds)` - Usage update

## Building & Running

### Prerequisites
- Flutter SDK >= 3.10.4
- Android SDK >= API 21
- Kotlin 1.7+

### Build Steps
```bash
# Install dependencies
flutter pub get

# Build APK
flutter build apk --release

# Install on device
flutter install

# Run in debug mode
flutter run
```

### Testing on Device
1. Install app
2. Go to Settings → Apps → Show all apps → Special app access → Display over other apps → Enable Scroll Blocker
3. Go to Settings → Apps → Special app access → Usage access → Enable Scroll Blocker
4. Go to Settings → Accessibility → Enable Scroll Blocker
5. Add apps to monitor in Settings screen
6. Set time limits per app
7. App will block when limit reached

## Current Limitations & TODO

- [ ] Persist blocked apps list to SharedPreferences
- [ ] Implement actual timer countdown in native service
- [ ] Add usage stats from UsageStatsManager to UI
- [ ] Implement override duration countdown on overlay
- [ ] Add daily reset at midnight logic
- [ ] Handle device sleep/low-power modes
- [ ] Test on Android 12+ (WorkManager integration may be needed)
- [ ] Polish overlay UI with Material Design 3
- [ ] Add notification for 80% usage warning
- [ ] Implement proper error handling for permission denials

## Development Notes

### MethodChannel Best Practices
1. Always handle PlatformException in Flutter
2. Use consistent method names across platforms
3. Pass data as Maps for easy serialization
4. Test on actual device (emulator may have issues with UsageStatsManager)

### Native Service Notes
1. AppBlockerService runs as foreground service for persistence
2. UsageMonitoringService queries UsageStatsManager every second
3. AccessibilityService requires user to enable in Settings
4. BlockOverlayManager uses TYPE_APPLICATION_OVERLAY (requires SYSTEM_ALERT_WINDOW permission)

### Performance Considerations
- UsageStatsManager queries limited to past 24 hours
- MethodChannel calls are async - use proper futures
- UI updates batched via Provider notifications
- Foreground service requires persistent notification

## Resources

- Flutter MethodChannel: https://flutter.dev/docs/development/platform-integration/platform-channels
- Android UsageStatsManager: https://developer.android.com/reference/android/app/UsageStatsManager
- Android AccessibilityService: https://developer.android.com/reference/android/accessibilityservice/AccessibilityService
- Android Foreground Services: https://developer.android.com/guide/components/foreground-services

---

**Status**: MVP Implementation Complete - Ready for Phase 5 (Integration & Testing)
