import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_settings_notifier.dart';
import 'providers/blocked_apps_notifier.dart';
import 'services/index.dart';
import 'screens/index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize storage service
  final storageService = StorageService();
  await storageService.initialize();

  runApp(MyApp(storageService: storageService));
}

class MyApp extends StatelessWidget {
  final StorageService storageService;

  const MyApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    final platformChannelService = PlatformChannelService();
    final timerService = TimerService(
      onAppBlocked: (packageName) {},
      onUsageUpdate: (packageName, remainingSeconds) {},
    );

    return MultiProvider(
      providers: [
        Provider<StorageService>(create: (context) => storageService),
        Provider<PlatformChannelService>(
          create: (context) => platformChannelService,
        ),
        Provider<TimerService>(create: (context) => timerService),
        ChangeNotifierProvider(
          create: (context) => AppIntegrationService(
            storageService: storageService,
            platformChannel: platformChannelService,
            timerService: timerService,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => BlockedAppsNotifier(storageService),
        ),
        ChangeNotifierProvider(
          create: (context) => AppSettingsNotifier(storageService),
        ),
      ],
      child: MaterialApp(
        title: 'Scroll Blocker',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const HomeScreen(),
        routes: {'/settings': (context) => const SettingsScreen()},
      ),
    );
  }
}
