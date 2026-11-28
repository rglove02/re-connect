// TEMP: notification debug buttons, remove this file when done
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../backend/reminders/reminder_providers.dart';

class DebugNotificationTools extends ConsumerWidget {
  const DebugNotificationTools({super.key});

  // Picks a random saved contact to use for the test notification.
  Future<void> _withRandomContact(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(ContactEntity contact) send,
  ) async {
    final contacts = await ref.read(contactsRepositoryProvider).watchContacts().first;
    if (!context.mounted) return;
    if (contacts.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Add a contact first')));
      return;
    }
    await send(contacts[Random().nextInt(contacts.length)]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.read(notificationServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ListTile(title: Text('Notification tests')),
        ListTile(
          leading: const Icon(Icons.notification_add_outlined),
          title: const Text('Show now'),
          subtitle: const Text('Notify about a random contact'),
          onTap: () => _withRandomContact(
            context,
            ref,
            (c) => notifications.debugShowNow(c.id, c.name),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: const Text('Schedule +10s'),
          subtitle: const Text('Notify about a random contact in 10 seconds'),
          onTap: () => _withRandomContact(
            context,
            ref,
            (c) => notifications.debugScheduleIn10s(c.id, c.name),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.fast_forward_outlined),
          title: const Text('Compressed day'),
          subtitle: const Text("A day's reminders, 2 minutes apart"),
          onTap: () async {
            final scheduler = ref.read(reminderSchedulerProvider);
            await notifications.requestPermissions(needsExactTiming: true);
            final plan = await scheduler.debugCompressedDay();
            for (final r in plan) {
              debugPrint('Compressed day: ${r.fireAt}  ${r.contactName}');
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.list_alt_outlined),
          title: const Text('Log plan'),
          subtitle: const Text('Print the schedule to the debug console'),
          onTap: () => ref.read(reminderSchedulerProvider).debugLogPlan(),
        ),
      ],
    );
  }
}
