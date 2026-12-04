import 'package:flutter/material.dart';
import '../notification_page/notif_type_page.dart';
import 'debug_notification_tools.dart';
import 'auto_log_page.dart';
import 'policy_page.dart';
import 'support_page.dart';
import '../onboarding_page/debug_onboarding_tools.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/clear_data_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

// A stateful widget that represents the settings page of the app, providing options for notifications, privacy policy, terms of service, support, and account data deletion.
class _SettingsPageState extends ConsumerState<SettingsPage> {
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
              'Clear App Data',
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

  // Shows a confirmation dialog before clearing all locally stored app data
  Future<void> _confirmDeleteAccountData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear App Data?'),
        content: const Text(
          'This will permanently delete all contacts, notes, '
          'interaction history and custom relationships stored in RE:Connect '
          'and reset saved settings. '
          'Contacts stored on your phone will not be affected. '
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

    if (confirmed != true || !mounted) return;

    String message;

    try {
     await ref.read(clearDataServiceProvider).clearAll();

      if (!mounted) return;

      // Refreshes the saved relationship types
      ref.invalidate(relationshipTypesProvider);

      message = 'App data successfully cleared.';
    } catch (_) {
      message = 'Could not clear app data. Please try again.';
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}