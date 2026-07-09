import 'package:provider/provider.dart';

import '../services/index.dart';

/// Provider for StorageService singleton
final storageServiceProvider = Provider<StorageService>(
  create: (final context) => StorageService(),
);

/// Provider for PlatformChannelService singleton
final platformChannelServiceProvider = Provider<PlatformChannelService>(
  create: (final context) => PlatformChannelService(),
);

/// Provider for TimerService singleton
final timerServiceProvider = Provider<TimerService>(
  create: (final context) => TimerService(
    onAppBlocked: (final packageName) {
      // Callback when app is blocked
    },
    onUsageUpdate: (final packageName, final remainingSeconds) {
      // Callback when usage is updated
    },
  ),
);
