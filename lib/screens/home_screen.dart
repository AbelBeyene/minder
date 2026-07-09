import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/blocked_app.dart';
import '../providers/blocked_apps_notifier.dart';
import '../services/app_integration_service.dart';
import '../services/platform_channel_service.dart';

/// Home screen showing dashboard of app usage and timers
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isRefreshing = false;
  final PlatformChannelService _platformService = PlatformChannelService();

  @override
  void initState() {
    super.initState();
    // Initialize app integration and blocked apps
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppIntegrationService>().initialize();
      context.read<BlockedAppsNotifier>().initialize();
    });
  }

  Future<void> _refreshUsageData() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    try {
      final blockedAppsNotifier = context.read<BlockedAppsNotifier>();

      // Refresh usage data for all tracked apps
      for (final app in blockedAppsNotifier.apps) {
        final usageMillis = await _platformService.getAppUsageTime(
          app.packageName,
        );
        final usageSeconds = usageMillis ~/ 1000;
        blockedAppsNotifier.updateAppUsage(app.packageName, usageSeconds);
      }
    } catch (e) {
      print('Error refreshing usage data: $e');
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scroll Blocker'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: _isRefreshing
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isRefreshing ? null : _refreshUsageData,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Consumer<BlockedAppsNotifier>(
        builder: (context, blockedAppsNotifier, child) {
          final apps = blockedAppsNotifier.apps;

          if (apps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apps, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 24),
                  Text(
                    'No apps to track',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the + button to add apps to monitor',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddAppDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add App'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index];
              return AppUsageCard(app: app);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAppDialog(context),
        tooltip: 'Add App',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddAppDialog(BuildContext context) async {
    // Get installed apps from device
    final platformChannel = context.read<PlatformChannelService>();
    final installedApps = await platformChannel.getInstalledApps();

    if (!context.mounted) return;

    if (installedApps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load installed apps'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select App to Monitor'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: installedApps.length,
            itemBuilder: (context, index) {
              final app = installedApps[index];
              final appName = app['appName'] ?? 'Unknown';
              final packageName = app['packageName'] ?? '';

              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.apps)),
                title: Text(appName),
                subtitle: Text(
                  packageName,
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () {
                  final newApp = BlockedApp(
                    packageName: packageName,
                    appName: appName,
                    dailyLimitSeconds: 600, // 10 minutes default
                    isEnabled: true,
                  );

                  context.read<BlockedAppsNotifier>().addApp(newApp);
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added $appName to tracking')),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

/// Card widget showing app usage progress
class AppUsageCard extends StatelessWidget {
  final BlockedApp app;

  const AppUsageCard({Key? key, required this.app}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = app.currentLimitSeconds > 0
        ? app.currentUsageSeconds / app.currentLimitSeconds
        : 0.0;

    final isBlocked = progress >= 1.0;
    final remainingSeconds = app.currentLimitSeconds - app.currentUsageSeconds;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App name and toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.appName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.packageName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Switch(
                      value: app.isEnabled,
                      onChanged: (value) {
                        context.read<BlockedAppsNotifier>().toggleAppMonitoring(
                          app.packageName,
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red[400],
                      tooltip: 'Remove app',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Remove App'),
                            content: Text(
                              'Remove ${app.appName} from tracking?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  context.read<BlockedAppsNotifier>().removeApp(
                                    app.packageName,
                                  );
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Removed ${app.appName}'),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status indicator
            if (isBlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '⏹ BLOCKED',
                  style: TextStyle(
                    color: Colors.red[900],
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '✓ ACTIVE',
                  style: TextStyle(
                    color: Colors.green[900],
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 12),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  isBlocked ? Colors.red : Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Usage time and limit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_formatSeconds(app.currentUsageSeconds)} / ${_formatSeconds(app.currentLimitSeconds)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (!isBlocked)
                  Text(
                    '${_formatSeconds(remainingSeconds.clamp(0, double.infinity).toInt())} left',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  )
                else
                  Text(
                    'Time\'s up!',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatSeconds(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}
