import 'package:flutter/material.dart';
import 'notif_adv_page.dart';

class NotifTypePage extends StatefulWidget {
  const NotifTypePage({super.key});

  @override
  State<NotifTypePage> createState() => _NotifTypePageState();
}

// A stateful widget that represents the notification settings page, allowing users to enable or disable push notifications and navigate to advanced notification settings.
class _NotifTypePageState extends State<NotifTypePage> {
  bool _pushEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive push notifications'),
            value: _pushEnabled,
            onChanged: (value) => setState(() => _pushEnabled = value),
          ),
          const Divider(height: 1),
          ListTile(
            //nulls it once push is false.
            enabled: _pushEnabled,
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Notification Times'),
            subtitle: const Text('Choose when to be notified'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotifAdvPage()),
              );
            },
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
