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
  bool? _birthdayEnabled;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = ref.read(notificationPreferencesProvider);

    final enabled = await preferences.loadPushEnabled();
    final birthdayEnabled = await preferences.loadBirthdayEnabled();

    if (!mounted) return;

    setState(() {
      _pushEnabled = enabled;
      _birthdayEnabled = birthdayEnabled;
    });
  }

  // Saves the choice, then cancels or reschedules reminders to match it.
  Future<void> _setPushEnabled(bool enabled) async {
    setState(() => _pushEnabled = enabled);

    final preferences = ref.read(notificationPreferencesProvider);
    final notifications = ref.read(notificationServiceProvider);
    final scheduler = ref.read(reminderSchedulerProvider);

    await preferences.savePushEnabled(enabled);
    if (enabled && !await notifications.areNotificationsAllowed()) {
      await notifications.requestPermissions();
    }
    unawaited(scheduler.sync());
  }

  // Saves the birthday reminder preference and updates notifications
  Future<void> _setBirthdayEnabled(bool enabled) async {
    setState(() => _birthdayEnabled = enabled);

    final preferences = ref.read(notificationPreferencesProvider);
    final notifications = ref.read(notificationServiceProvider);
    final scheduler = ref.read(reminderSchedulerProvider);

    await preferences.saveBirthdayEnabled(enabled);
    if (enabled && !await notifications.areNotificationsAllowed()) {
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
            secondary: const Icon(Icons.phone_outlined),
            title: const Text('Reach-out Reminders'),
            subtitle: const Text('Remind me to stay in touch with my contacts'),
            value: pushEnabled,
            onChanged: _pushEnabled == null ? null : _setPushEnabled,
          ),
          const Divider(height: 1),

          SwitchListTile(
            secondary: const Icon(Icons.cake_outlined),
            title: const Text('Birthday Reminders'),
            subtitle: const Text('Notify me on my contacts\' birthdays'),
            value: _birthdayEnabled ?? false,
            onChanged: _birthdayEnabled == null ? null : _setBirthdayEnabled,
          ),
          const Divider(height: 1),

          ListTile(
            //nulls it once push is false.
            enabled: pushEnabled,
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Notification Times'),
            subtitle: const Text('Choose when to receive reach-out reminders'),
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
