import 'package:flutter/material.dart';
import 'mock_contacts.dart';
import '../../models/contact.dart';
import '../../models/reminder.dart';
import 'contact_map.dart';
import 'mock_reminders.dart';
import 'upcoming_list.dart';
import 'home_header.dart';
import 'mock_tags.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            const HomeHeader(),

            // MAP: floating contact bubbles
            Expanded(
              child: ContactMap(
                contacts: mockContacts,
                onContactTapped: _onBubbleTapped,
                tagColors: mockTagColors,
              ),
            ),

            const Divider(height: 1),

            // UPCOMING REMINDERS
            SizedBox(
              height: 220,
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
