import 'dart:async';
import 'package:flutter/material.dart';

/// Full-screen overlay shown when an app is blocked
class BlockedOverlayScreen extends StatefulWidget {
  final String appName;
  final int overrideDurationSeconds;
  final VoidCallback onOverride;

  const BlockedOverlayScreen({
    Key? key,
    required this.appName,
    required this.overrideDurationSeconds,
    required this.onOverride,
  }) : super(key: key);

  @override
  State<BlockedOverlayScreen> createState() => _BlockedOverlayScreenState();
}

class _BlockedOverlayScreenState extends State<BlockedOverlayScreen> {
  late int _remainingSeconds;
  late bool _showOverrideOption;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.overrideDurationSeconds;
    _showOverrideOption = _remainingSeconds > 0;

    // Start countdown timer if override is available
    if (_remainingSeconds > 0) {
      _startCountdown();
    }
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds == 0) {
            _showOverrideOption = false;
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('App Blocked'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.block, size: 100, color: Colors.red),
              const SizedBox(height: 32),
              Text(
                'Time\'s Up!',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'You\'ve reached your limit for',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                widget.appName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              if (_showOverrideOption)
                ElevatedButton.icon(
                  onPressed: widget.onOverride,
                  icon: const Icon(Icons.timer),
                  label: Text(
                    'Override ($_remainingSeconds sec)',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    backgroundColor: Colors.orange,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple indicator widget for the overlay status
class BlockedIndicator extends StatelessWidget {
  final String appName;
  final Duration? countdownDuration;

  const BlockedIndicator({
    Key? key,
    required this.appName,
    this.countdownDuration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          const Icon(Icons.block, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$appName is blocked',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (countdownDuration != null)
            Text(
              '${countdownDuration!.inSeconds}s',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
