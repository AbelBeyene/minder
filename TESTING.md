# Scroll Blocker - Testing & Deployment Guide

## Prerequisites

### Android Device Requirements
- Android 11+ (recommended Android 12+)
- Minimum 100MB free storage
- Developer mode enabled
- USB debugging enabled (if testing via USB)

### Development Environment
- Flutter SDK >= 3.10.4
- Android SDK Platform API 31+ (recommended 33+)
- Kotlin 1.7+
- Gradle 7.0+

## Build Instructions

### Debug Build
```bash
cd /home/abel/Documents/Projects/minder

# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Or build APK for manual installation
flutter build apk --debug
```

### Release Build
```bash
# Build optimized APK
flutter build apk --release

# Build App Bundle for Play Store
flutter build appbundle --release
```

### Device Installation
```bash
# Install APK on connected device
adb install build/app/outputs/apk/release/app-release.apk

# Or via flutter
flutter install
```

## Permissions Setup (Device)

After installing, enable required permissions on device:

1. **Usage Access** (Required for tracking)
   - Settings → Apps → Show all apps → Special app access → Usage access
   - Enable "Scroll Blocker"

2. **Display Over Other Apps** (Required for overlay)
   - Settings → Apps → Show all apps → Special app access → Display over other apps
   - Enable "Scroll Blocker"

3. **Accessibility Service** (Optional but recommended)
   - Settings → Accessibility → Downloaded apps
   - Enable "Scroll Blocker"
   - Enable "Monitor app usage"

## Testing Checklist

### Phase 1: App Launch & UI
- [ ] App launches without crashing
- [ ] Home screen displays with empty state initially
- [ ] FAB navigates to Settings screen
- [ ] Back button works from Settings
- [ ] Theme applies correctly

### Phase 2: Settings Screen
- [ ] Settings load without errors
- [ ] Can toggle service enabled/disabled
- [ ] Can toggle notifications
- [ ] Can toggle warning at 80%
- [ ] Can toggle auto-reset at midnight
- [ ] Can set override duration
- [ ] Reset daily usage button works
- [ ] Data persists after app restart

### Phase 3: Storage & Persistence
- [ ] SharedPreferences initializes
- [ ] Settings saved and loaded correctly
- [ ] App list saved and persists
- [ ] Usage time persists
- [ ] Can modify limits per app

### Phase 4: Native Communication
- [ ] Blocker service starts on app launch
- [ ] Usage stats update in real-time
- [ ] Can show/hide overlay
- [ ] Overlay appears full-screen
- [ ] Overlay blocks touch input
- [ ] Overlay hides correctly

### Phase 5: Usage Tracking
- [ ] Open monitored app → usage increases
- [ ] Close app → usage stops increasing
- [ ] Usage updates every second
- [ ] Usage resets at midnight (if enabled)
- [ ] Multiple apps tracked independently

### Phase 6: Blocking Logic
- [ ] App blocked when limit reached
- [ ] Overlay shows for blocked app
- [ ] Override button appears on overlay
- [ ] Can override for configured duration
- [ ] Override countdown works
- [ ] Blocked app cannot be interacted with

### Phase 7: Edge Cases
- [ ] Device sleep → service resumes
- [ ] App closed → service continues running
- [ ] Device restart → service restarts
- [ ] Multiple apps blocked → handles correctly
- [ ] Permission denied → graceful error handling
- [ ] Low memory → service persists

## Debugging Guide

### Logs
```bash
# View Flutter logs
flutter logs

# View Android logs
adb logcat | grep "AppBlocker"
adb logcat | grep "UsageMonitoring"
adb logcat | grep "AccessibilityService"

# Or use logcat GUI
adb logcat
```

### Common Issues

#### Issue: App crashes on startup
**Solution:**
- Check flutter logs for exceptions
- Verify all permissions granted
- Ensure SharedPreferences initialized

#### Issue: Usage not tracking
**Solution:**
- Verify Usage access permission enabled
- Check UsageStatsManager queries
- Verify UsageMonitoringService running
- Check logcat for errors

#### Issue: Overlay not showing
**Solution:**
- Verify Display over other apps permission
- Check BlockOverlayManager logs
- Verify MethodChannel communication
- Check for window manager errors

#### Issue: MethodChannel call fails
**Solution:**
- Verify channel name matches: `com.example.minder/blocker`
- Check MainActivity has platform channel setup
- Verify method names match exactly
- Check native service is running

#### Issue: AccessibilityService not working
**Solution:**
- Verify enabled in Settings → Accessibility
- Check accessibility service config XML
- Verify BIND_ACCESSIBILITY_SERVICE permission
- Restart accessibility service

### Testing MethodChannel

Create a test method in MainActivity to verify:
```kotlin
// In MainActivity.kt, add test in setMethodCallHandler
"test" -> {
    Log.d(TAG, "Test method called successfully")
    result(mapOf("status" to "connected"))
}
```

Then test from Flutter:
```dart
try {
  final result = await platform.invokeMethod('test');
  print('Channel connected: $result');
} catch (e) {
  print('Channel error: $e');
}
```

## Performance Testing

### Memory Usage
```bash
# Monitor memory with Android Monitor
adb shell dumpsys meminfo com.example.minder

# Check for memory leaks
adb logcat | grep "memory"
```

### Battery Usage
- Open Settings → Battery → App battery usage
- Check Scroll Blocker battery impact
- Foreground service should show significant usage
- If unusual, check for busy waits or excessive logging

### CPU Usage
```bash
adb shell top -m 10
# Look for minder process CPU usage
```

## Deployment

### Play Store

1. **Prepare app:**
   ```bash
   flutter build appbundle --release
   # Signs with keystore
   ```

2. **Upload to Play Console:**
   - Sign in to Google Play Console
   - Create new app or select existing
   - Fill out app information
   - Upload signed app bundle
   - Fill out store listing
   - Review content rating
   - Set pricing & distribution
   - Submit for review

3. **Review process:** Typically 2-24 hours

### Manual Distribution

1. Build signed APK:
   ```bash
   flutter build apk --release
   ```

2. Share via:
   - Direct file transfer
   - Cloud storage (Google Drive, OneDrive)
   - Custom website

## Rollback Plan

If critical issue found:
```bash
# Pull previous version from Play Store
# Or rebuild with bug fixes

flutter clean
flutter pub get
flutter build apk --release

# Re-upload to Play Store
```

## Monitoring

### Crash Reporting
- Setup Firebase Crashlytics (optional)
- Monitor error logs daily
- Address crashes with priority

### User Feedback
- Monitor Play Store reviews
- Address common complaints
- Implement feature requests with high demand

### Performance Metrics
- Track average session duration
- Monitor crash rate
- Track feature usage
- Monitor permissions acceptance rate

## Troubleshooting Checklist

```
❌ App won't build?
  → flutter clean && flutter pub get
  → Check Android SDK version >= 31
  → Verify Java SDK installed

❌ App crashes on launch?
  → Check Flutter logs
  → Verify SharedPreferences permission
  → Check AndroidManifest.xml syntax

❌ Services won't start?
  → Check foreground service notification
  → Verify permission grants
  → Check Android version compatibility

❌ Overlay not showing?
  → Verify Display over other apps permission
  → Check window manager configuration
  → Test with simple overlay first

❌ No usage tracking?
  → Enable Usage access permission
  → Check accessibility service enabled
  → Verify UsageStatsManager queries working

❌ Crashes on Android 12+?
  → Add WorkManager if needed for persistence
  → Update foreground service type
  → Check notification channel creation
```

## Next Steps for Production

- [ ] Add analytics (Firebase or similar)
- [ ] Implement crash reporting
- [ ] Add user support documentation
- [ ] Create help/FAQ screen in app
- [ ] Setup push notifications (if needed)
- [ ] Regular security audits
- [ ] Monitor device compatibility reports

---

**Last Updated**: January 18, 2026
**Status**: MVP Ready for Testing
