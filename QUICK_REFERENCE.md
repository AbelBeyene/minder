# Scroll Blocker - Quick Reference

## Build & Run

```bash
# Debug
flutter run

# Release APK
flutter build apk --release

# App Bundle (Play Store)
flutter build appbundle --release

# Clean build
flutter clean && flutter pub get && flutter run
```

## File Locations

| Purpose | Path |
|---------|------|
| Main App | `lib/main.dart` |
| Screens | `lib/screens/` |
| State | `lib/providers/` |
| Services | `lib/services/` |
| Models | `lib/models/` |
| Android Native | `android/app/src/main/kotlin/com/example/minder/` |
| Manifest | `android/app/src/main/AndroidManifest.xml` |

## Key Classes

### Flutter
- **HomeScreen** - Dashboard with app usage
- **SettingsScreen** - Configuration UI
- **BlockedAppsNotifier** - Manages blocked apps state
- **AppSettingsNotifier** - Manages settings state
- **AppIntegrationService** - Bridges Flutter/Native
- **PlatformChannelService** - MethodChannel wrapper
- **StorageService** - SharedPreferences wrapper

### Kotlin
- **MainActivity** - MethodChannel setup + entry point
- **AppBlockerService** - Foreground service for persistence
- **UsageMonitoringService** - Tracks app usage
- **BlockOverlayManager** - Renders block overlay
- **AccessibilityService** - Detects app opens

## MethodChannel

```
Channel: com.example.minder/blocker
Location: MainActivity.kt configureFlutterEngine()
```

### Available Methods
```
startBlocker()
stopBlocker()
showOverlay(appName, overrideDuration)
hideOverlay()
getUsageTime(packageName)
```

## State Management

Provider-based with:
- **BlockedAppsNotifier** - App list & usage
- **AppSettingsNotifier** - Settings preferences
- **AppIntegrationService** - Native integration

## Permissions Required

1. **Usage access** - For tracking
2. **Display over other apps** - For overlay
3. **Accessibility service** - For app detection

## Common Tasks

### Add a new screen
```dart
// 1. Create lib/screens/new_screen.dart
// 2. Export in lib/screens/index.dart
// 3. Add route in main.dart
```

### Update state
```dart
// 1. Modify notifier class
// 2. Call notifyListeners()
// 3. UI auto-updates via Consumer
```

### Add native method
```kotlin
// 1. Add method in MainActivity setMethodCallHandler
// 2. Implement native logic
// 3. Call from Flutter via invokeMethod
```

## Testing Workflow

1. Connect device
2. Enable developer mode & USB debugging
3. Grant permissions in Settings
4. `flutter run`
5. Test in app
6. Check `adb logcat` for errors

## Debugging

```bash
# View Flutter logs
flutter logs

# View Android logs (filtered)
adb logcat | grep "AppBlocker"

# View all Android logs
adb logcat

# Get device info
adb shell getprop ro.build.version.release

# Check permissions
adb shell pm list permissions
```

## Code Navigation

```
lib/
├── main.dart ..................... App entry + Provider setup
├── screens/home_screen.dart ....... Dashboard (first screen)
├── providers/blocked_apps_notifier. App state
├── services/platform_channel_service MethodChannel wrapper
└── models/blocked_app.dart ........ Data model

android/
└── MainActivity.kt ................ MethodChannel + services start
```

## Verification Checklist

- [ ] `flutter pub get` completes
- [ ] `flutter run` launches without errors
- [ ] Home screen displays
- [ ] Settings navigate correctly
- [ ] No errors in Flutter logs
- [ ] No errors in Android logcat
- [ ] Permissions granted on device
- [ ] Usage tracking working
- [ ] Block overlay shows

## Emergency Troubleshooting

```bash
# If app won't build
flutter clean
flutter pub get
flutter build apk --debug

# If MethodChannel fails
adb logcat | grep "MainActivity"
# Check channel name: com.example.minder/blocker

# If no tracking
adb shell appops get com.example.minder
# Check PACKAGE_USAGE_STATS is granted

# If overlay doesn't show
adb shell appops get com.example.minder SYSTEM_ALERT_WINDOW
# Verify it's allowed (0=allowed)
```

## File Structure Summary

```
minder/
├── lib/                          Flutter source
│   ├── main.dart
│   ├── models/
│   ├── services/
│   ├── providers/
│   └── screens/
├── android/
│   └── app/src/main/
│       ├── kotlin/com/example/minder/   Kotlin code
│       ├── res/                         Resources
│       └── AndroidManifest.xml
├── pubspec.yaml                  Dependencies
├── analysis_options.yaml         Linting
├── README.md                     Documentation
├── IMPLEMENTATION.md             Architecture
├── TESTING.md                    Testing guide
└── QUICK_REFERENCE.md            This file
```

## Performance Tips

1. **Battery**: Foreground service reduces suspension
2. **Memory**: Provider efficiently manages state
3. **Storage**: SharedPreferences keeps data small
4. **Network**: No cloud sync (local only)

## Next Steps

1. ✅ Complete MVP
2. ⏳ Run on multiple devices
3. ⏳ Optimize performance
4. ⏳ Prepare Play Store listing
5. ⏳ Beta testing
6. ⏳ Release

---

**Last Updated**: January 18, 2026
