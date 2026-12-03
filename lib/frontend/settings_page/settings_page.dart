import 'package:flutter/material.dart';
import '../notification_page/notif_type_page.dart';
import 'debug_notification_tools.dart';
import 'auto_log_page.dart';
import 'policy_page.dart';
import 'support_page.dart';
import '../onboarding_page/debug_onboarding_tools.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

// A stateful widget that represents the settings page of the app, providing options for notifications, privacy policy, terms of service, support, and account data deletion.
class _SettingsPageState extends State<SettingsPage> {
  void _openPolicy(String title, String body) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PolicyPage(title: title, body: body),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotifTypePage()),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.phone_callback_outlined),
            title: const Text('Call logging'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AutoLogPage())
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openPolicy('Privacy Policy', privacyPolicyBody),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openPolicy('Terms of Service', termsOfServiceBody),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.support_agent_outlined),
            title: const Text('Support'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SupportPage()),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.delete_forever_outlined,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'Delete Account Data',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _confirmDeleteAccountData,
          ),
          const Divider(height: 1),
          // TEMP: notification debug buttons, remove when done
          const DebugNotificationTools(),
          const DebugOnboardingTools(),
        ],
      ),
    );
  }

  // A private method that shows a confirmation dialog for deleting account data. If confirmed, it displays a snackbar indicating that the deletion request has been made.
  Future<void> _confirmDeleteAccountData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account Data?'),
        content: const Text(
          'This will permanently delete your account data. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account data deletion requested.')),
      );
    }
  }
}