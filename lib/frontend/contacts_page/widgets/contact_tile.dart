import 'package:flutter/material.dart';
import '../../../../backend/contacts_repository.dart';

class ContactTile extends StatelessWidget {
  const ContactTile({super.key, required this.contact, required this.onTap});

  final ContactEntity contact;
  final VoidCallback onTap;

  static String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words
      .take(2)
      .map((w) => String.fromCharCode(w.runes.first).toUpperCase())
      .join();
    return letters.isEmpty ? '?' : letters;
  }

  @override
  Widget build(BuildContext context) {
    final detail = [
      if (contact.phoneNumber != null && contact.phoneNumber!.isNotEmpty) {
        contact.phoneNumber!
      },
      if (contact.relationshipLabel.isNotEmpty) {
        contact.relationshipLabel
      }
    ].join(' . ');

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Text(_initials(contact.name))),
      title: Text(contact.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: detail.isEmpty ? null : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: contact.notificationsEnabled ? null : Icon(Icons.notifications_off_outlined, size: 18, color: Theme.of(context).colorScheme.outline)
    );
  }
}