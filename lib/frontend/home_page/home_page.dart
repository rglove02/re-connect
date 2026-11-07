import 'package:flutter/material.dart';
import 'mock_contacts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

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
                alignment: Alignment.center,
                child: Text('Map: ${mockContacts.length} contacts'),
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
