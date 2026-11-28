import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/reminders/reminder_providers.dart';
import 'notif_adv_page.dart';

class NotifTypePage extends ConsumerStatefulWidget {
  const NotifTypePage({super.key});

  @override
  ConsumerState<NotifTypePage> createState() => _NotifTypePageState();
}

// A stateful widget that represents the notification settings page, allowing users to enable or disable push notifications and navigate to advanced notification settings.
class _NotifTypePageState extends ConsumerState<NotifTypePage> {
  // Null until the saved choice has loaded.
  bool? _pushEnabled;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final enabled =
        await ref.read(notificationPreferencesProvider).loadPushEnabled();
    if (!mounted) return;
    setState(() => _pushEnabled = enabled);
  }

  // Saves the choice, then cancels or reschedules reminders to match it.
  Future<void> _setPushEnabled(bool enabled) async {
    setState(() => _pushEnabled = enabled);

    final preferences = ref.read(notificationPreferencesProvider);
    final notifications = ref.read(notificationServiceProvider);
    final scheduler = ref.read(reminderSchedulerProvider);

    await preferences.savePushEnabled(enabled);
    if (enabled) {
      await notifications.requestPermissions();
    }
    unawaited(scheduler.sync());
  }

  @override
  Widget build(BuildContext context) {
    final pushEnabled = _pushEnabled ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive push notifications'),
            value: pushEnabled,
            onChanged: _pushEnabled == null ? null : _setPushEnabled,
          ),
          const Divider(height: 1),
          ListTile(
            //nulls it once push is false.
            enabled: pushEnabled,
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Notification Times'),
            subtitle: const Text('Choose when to be notified'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotifAdvPage()),
              );
            },
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
