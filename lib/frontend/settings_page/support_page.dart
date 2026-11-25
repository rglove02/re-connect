import 'package:flutter/material.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Frequently asked questions
          Text(
            'Frequently Asked Questions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),

          const Card(
            child: Column(
              children: [
                ExpansionTile(
                  title: Text('How do I change a reminder frequency?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Open a contact, edit their contact details, '
                        'select a new reminder frequency and save your changes.',
                      ),
                    ),
                  ],
                ),

                ExpansionTile(
                  title: Text('How do I delete a specific contact?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Open the contact details page, scroll to the '
                        'bottom and select Delete Contact.',
                      ),
                    ),
                  ],
                ),

                ExpansionTile(
                  title: Text(
                    'Does deleting a contact delete them from my phone?',
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No. Deleting a contact from RE:Connect only '
                        'removes them from the app.',
                      ),
                    ),
                  ],
                ),

                ExpansionTile(
                  title: Text('How do I import contacts?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Open the Contacts page, select Import from phone '
                        'and choose the contacts you want to import.',
                      ),
                    ),
                  ],
                ),

                ExpansionTile(
                  title: Text('How do I log an interaction?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Open a contact\'s details and select Log Interaction. '
                        'You can record how you contacted them and add notes.',
                      ),
                    ),
                  ],
                ),

                ExpansionTile(
                  title: Text('Where is my information stored?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Your contacts, notes and interaction history '
                        'are stored locally on your device.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Explains the permissions used by the app
          Text(
            'App Permissions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),

          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.contacts_outlined),
                  title: Text('Contacts'),
                  subtitle: Text(
                    'Allows RE:Connect to import existing contacts '
                    'from your phone.',
                  ),
                ),

                Divider(height: 1),

                ListTile(
                  leading: Icon(Icons.notifications_outlined),
                  title: Text('Notifications'),
                  subtitle: Text(
                    'Allows RE:Connect to send reminders when '
                    'it is time to reach out to someone.',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'You can manage app permissions through your device settings.',
          ),
        ],
      ),
    );
  }
}
