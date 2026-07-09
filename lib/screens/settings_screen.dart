import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/blocked_app.dart';
import '../providers/app_settings_notifier.dart';
import '../providers/blocked_apps_notifier.dart';

/// Settings screen for configuring app limits and preferences
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppSettingsNotifier>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: Consumer2<AppSettingsNotifier, BlockedAppsNotifier>(
        builder: (context, settingsNotifier, blockedAppsNotifier, child) {
          return ListView(
            children: [
              // App Limits Section
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'App Limits',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ...blockedAppsNotifier.apps.map((app) {
                return AppLimitTile(
                  app: app,
                  onLimitChanged: (newLimit) {
                    blockedAppsNotifier.updateAppLimit(
                      app.packageName,
                      newLimit,
                    );
                  },
                );
              }).toList(),
              const Divider(),
              // General Settings Section
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'General',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              // Service enabled toggle
              SwitchListTile(
                title: const Text('Service Enabled'),
                subtitle: const Text('Enable/disable monitoring'),
                value: settingsNotifier.settings.isServiceEnabled,
                onChanged: (value) {
                  settingsNotifier.toggleServiceEnabled();
                },
              ),
              // Notifications toggle
              SwitchListTile(
                title: const Text('Notifications'),
                subtitle: const Text('Show usage notifications'),
                value: settingsNotifier.settings.notificationsEnabled,
                onChanged: (value) {
                  settingsNotifier.toggleNotifications();
                },
              ),
              // Warning notification toggle
              SwitchListTile(
                title: const Text('80% Warning'),
                subtitle: const Text('Notify when reaching 80% of limit'),
                value: settingsNotifier.settings.showWarningNotification,
                onChanged: (value) {
                  settingsNotifier.toggleWarningNotification();
                },
              ),
              // Auto reset at midnight toggle
              SwitchListTile(
                title: const Text('Auto Reset at Midnight'),
                subtitle: const Text('Reset daily usage at midnight'),
                value: settingsNotifier.settings.autoResetAtMidnight,
                onChanged: (value) {
                  settingsNotifier.toggleAutoResetAtMidnight();
                },
              ),
              // Override duration
              ListTile(
                title: const Text('Override Duration'),
                subtitle: Text(
                  '${settingsNotifier.settings.overrideDurationSeconds} seconds',
                ),
                trailing: const Icon(Icons.edit),
                onTap: () {
                  _showOverrideDurationDialog(context, settingsNotifier);
                },
              ),
              const Divider(),
              // Reset data button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    blockedAppsNotifier.resetDailyUsage();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Usage data reset')),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset Daily Usage'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showOverrideDurationDialog(
    BuildContext context,
    AppSettingsNotifier settingsNotifier,
  ) {
    final controller = TextEditingController(
      text: settingsNotifier.settings.overrideDurationSeconds.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Override Duration (seconds)'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter seconds',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final value = int.tryParse(controller.text) ?? 30;
              settingsNotifier.setOverrideDuration(value);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

/// Tile for configuring individual app limit
class AppLimitTile extends StatefulWidget {
  final BlockedApp app;
  final Function(int) onLimitChanged;

  const AppLimitTile({
    Key? key,
    required this.app,
    required this.onLimitChanged,
  }) : super(key: key);

  @override
  State<AppLimitTile> createState() => _AppLimitTileState();
}

class _AppLimitTileState extends State<AppLimitTile> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.app.currentLimitSeconds ~/ 60;
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(widget.app.appName),
      subtitle: Text('${_minutes} minutes'),
      trailing: IconButton(
        icon: const Icon(Icons.edit),
        onPressed: () => _showEditLimitDialog(),
      ),
    );
  }

  void _showEditLimitDialog() {
    final controller = TextEditingController(text: _minutes.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set limit for ${widget.app.appName}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Minutes',
            suffix: Text('min'),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newMinutes = int.tryParse(controller.text) ?? _minutes;
              setState(() {
                _minutes = newMinutes;
              });
              widget.onLimitChanged(newMinutes * 60);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
