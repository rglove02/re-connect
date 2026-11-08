import 'package:flutter/material.dart';
import 'mock_contacts.dart';
import '../../models/contact.dart';
import 'contact_map.dart';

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 120,
              color: Colors.blue.shade100,
              alignment: Alignment.center,
              child: const Text('Header'),
            ),

            // MAP: floating contact bubbles
            Expanded(
              child: Container(
                color: Colors.green.shade100,
                child: ClipRect(
                  child: OverflowBox(
                    minWidth: ContactMap.canvasSize.width,
                    maxWidth: ContactMap.canvasSize.width,
                    minHeight: ContactMap.canvasSize.height,
                    maxHeight: ContactMap.canvasSize.height,
                    child: ContactMap(
                      contacts: mockContacts,
                      onContactTapped: _onBubbleTapped,
                    ),
                  ),
                ),
              ),
            ),

            // UPCOMING REMINDERS
            Container(
              height: 220,
              color: Colors.orange.shade100,
              alignment: Alignment.center,
              child: const Text('Upcoming'),
            ),
          ],
        ),
      ),
    );
  }
}
