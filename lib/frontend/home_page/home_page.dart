import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/contact.dart';
import '../../models/reminder.dart';
import 'home_contacts.dart';
import 'contact_map.dart';
import 'mock_reminders.dart';
import 'upcoming_list.dart';
import 'home_header.dart';
import 'mock_tags.dart';
import 'edge_fade.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

//  A stateful widget that represents the home page of the app, displaying a header, a map of contacts, and a list of upcoming reminders.
class _HomePageState extends ConsumerState<HomePage> {

  void _onBubbleTapped(Contact contact) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('Tapped ${contact.name}')),

      // // For Testing
      // SnackBar(content: Text(
      //   '${contact.name}: ${contact.recentCount} recent, '
      //   'overdue: ${contact.isOverdue}',
      // )),
    );
  }

  void _onReminderTapped(Reminder reminder) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('Open reminder for ${reminder.contactName}')),
    );
  }

  // Builds the widget tree for the HomePage, including a header, a contact map, and an upcoming reminders list.
  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(homeContactsProvider);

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
                  return EdgeFade(
                    child: ContactMap(
                      contacts: contacts,
                      onContactTapped: _onBubbleTapped,
                      tagColors: mockTagColors,
                    ),
                  );
                },
              ),
            ),

            // UPCOMING REMINDERS
            SizedBox(
              height: 240,
              child: UpcomingList(
                reminders: mockReminders,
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