import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../backend/contacts_providers.dart';
import '../backend/reminders/reminder_providers.dart';
import '../notification_page/notif_type_page.dart';
import 'debug_notification_tools.dart';
import 'policy_page.dart';
import 'support_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _clearing = false;

  void _openPolicy(String title, String body) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PolicyPage(title: title, body: body)),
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
            trailing: _clearing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right),
            enabled: !_clearing,
            onTap: _confirmDeleteAccountData,
          ),
          const Divider(height: 1),
          // TEMP: notification debug buttons, remove when done
          const DebugNotificationTools(),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccountData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Account Data?'),
        content: const Text(
          'This will permanently delete all contacts, interactions, '
          'relationship defaults, and reminder settings. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _clearing = true);
    try {
      // 1. Actually clear everything.
      await ref.read(clearDataServiceProvider).clearAll();

      // 2. Force the reminder scheduler to rebuild its plan from the now-empty DB.
      await ref.read(reminderSchedulerProvider).sync();

      // 3. Drop any cached AsyncValues so the UI reflects the wipe.
      ref.invalidate(contactsProvider);
      ref.invalidate(relationshipTypesProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data cleared.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not clear data: $e')),
      );
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }
}