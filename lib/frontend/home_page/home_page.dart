import 'package:flutter/material.dart';
import 'mock_contacts.dart';
import '../../models/contact.dart';
import '../../models/reminder.dart';
import 'contact_map.dart';
import 'mock_reminders.dart';
import 'upcoming_list.dart';
import 'home_header.dart';
import 'mock_tags.dart';
import 'edge_fade.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/reminders/reminder_providers.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

//  A stateful widget that represents the home page of the app, displaying a header, a map of contacts, and a list of upcoming reminders.
class _HomePageState extends State<HomePage> {

  void _onBubbleTapped(Contact contact) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('Tapped ${contact.name}')),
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
    return Scaffold(
      appBar: const HomeHeader(),
      // TEMP: notification debug buttons, remove when done
      floatingActionButton: Consumer(
        builder: (context, ref, _) {
          final n = ref.read(notificationServiceProvider);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.extended(
                heroTag: 'dbg_now',
                onPressed: n.debugShowNow,
                label: const Text('Show now'),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.extended(
                heroTag: 'dbg_10s',
                onPressed: n.debugScheduleIn10s,
                label: const Text('Schedule +10s'),
              ),
            ],
          );
        },
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [

            // MAP: floating contact bubbles
            Expanded(
              child:EdgeFade(
                child: ContactMap(
                  contacts: mockContacts,
                  onContactTapped: _onBubbleTapped,
                  tagColors: mockTagColors,
                ),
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
