import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/contact.dart';
import '../../models/reminder.dart';
import 'home_contacts.dart';
import 'contact_map.dart';
import 'home_reminders.dart';
import 'upcoming_list.dart';
import '../../backend/call_log/call_launcher.dart';
import '../../backend/contacts_providers.dart';
import 'home_header.dart';
import 'mock_tags.dart';
import '../contacts_page/contacts_details_page.dart';

enum _ReminderAction { profile, call }

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

//  A stateful widget that represents the home page of the app, displaying a header, a map of contacts, and a list of upcoming reminders.
class _HomePageState extends ConsumerState<HomePage> {

  void _onBubbleTapped(Contact contact) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ContactDetailPage(contactId: int.parse(contact.id)),
      ),
    );
  }

  // Asks whether to open the profile or call right away.
  Future<void> _onReminderTapped(Reminder reminder) async {
    final contactId = int.parse(reminder.contactId);

    // Birthday reminders open the contact's profile
    if (reminder.type == ReminderType.birthday) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ContactDetailPage(contactId: contactId),
        ),
      );
      return;
    }
    
    final contacts = ref.read(contactsProvider).asData?.value ?? const [];
    final phone = contacts
        .where((c) => c.id == contactId)
        .map((c) => c.phoneNumber?.trim() ?? '')
        .firstWhere((_) => true, orElse: () => '');

    final choice = await showDialog<_ReminderAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Reach out to ${reminder.contactName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _ReminderAction.profile),
            child: const Text('Go to profile'),
          ),
          if (phone.isNotEmpty)
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pop(dialogContext, _ReminderAction.call),
              icon: const Icon(Icons.call),
              label: const Text('Call now'),
            ),
        ],
      ),
    );
    if (!mounted || choice == null) return;

    switch (choice) {
      case _ReminderAction.profile:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ContactDetailPage(contactId: contactId),
          ),
        );
      case _ReminderAction.call:
        await callContact(context, ref, contactId: contactId, number: phone);
    }
  }

  // Builds the widget tree for the HomePage, including a header, a contact map, and an upcoming reminders list.
  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(homeContactsProvider);
    final reminders = ref.watch(homeRemindersProvider).asData?.value ?? const <Reminder>[];

    return Scaffold(
      appBar: const HomeHeader(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // MAP: floating contact bubbles
            Expanded(
              child: contactsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Center(
                  child: Text("Couldn't load your contacts."),
                ),
                data: (contacts) {
                  if (contacts.isEmpty) return const _EmptyMap();
                    return ContactMap(
                      contacts: contacts,
                      onContactTapped: _onBubbleTapped,
                      tagColors: mockTagColors,
                    );
                },
              ),
            ),

            // UPCOMING REMINDERS
            SizedBox(
              height: 240,
              child: UpcomingList(
                reminders: reminders,
                onReminderTapped: _onReminderTapped,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Shown when a user has no contacts yet
class _EmptyMap extends StatelessWidget {
  const _EmptyMap();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bubble_chart_outlined, size: 48, color: muted),
            const SizedBox(height: 12),
            Text('No contacts yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              "Add people on the Contacts tab and they'll show up here.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}