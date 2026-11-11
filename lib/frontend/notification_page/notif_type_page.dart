import 'package:flutter/material.dart';
import 'notif_adv_page.dart';

class NotifTypePage extends StatefulWidget {
  const NotifTypePage({super.key});

  @override
  State<NotifTypePage> createState() => _NotifTypePageState();
}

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
            // A null onTap greys the tile out and makes it untappable.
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
