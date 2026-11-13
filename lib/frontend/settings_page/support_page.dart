import 'package:flutter/material.dart';

//  A stateless widget that represents the support page of the app, providing users with contact options and frequently asked questions.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Need help?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Reach out to us through any of the channels below, or browse '
            'the FAQs for quick answers.',
            style: TextStyle(height: 1.5),
          ),
          const SizedBox(height: 24),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email support'),
                  subtitle: const Text('support@example.com'),
                  onTap: () {
                    // TODO: open mail client via url_launcher
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Help center'),
                  subtitle: const Text('example.com/help'),
                  onTap: () {
                    // TODO: launch URL
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Report a bug'),
                  subtitle: const Text('Tell us what went wrong'),
                  onTap: () {
                    // TODO: open a form or prefilled email
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            title: const Text('How do I reset my password?'),
            children: const [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  'Go to the login screen and tap "Forgot password". '
                  'You will receive a reset link by email.',
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('How do I delete my data?'),
            children: const [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  'Open Settings, then tap "Delete Account Data" and '
                  'confirm the prompt.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}