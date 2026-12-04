import 'package:flutter/material.dart';

import '../../../backend/contacts_repository.dart';
import 'contact_avatar.dart';

// A widget that displays a contact in a list tile format, with optional interaction logging.
class ContactTile extends StatelessWidget {
  const ContactTile({
    super.key,
    required this.contact,
    required this.onTap,
    this.onLogInteraction,
  });

  final ContactEntity contact;
  final VoidCallback onTap;
  final VoidCallback? onLogInteraction;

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
      if (contact.phoneNumber != null && contact.phoneNumber!.isNotEmpty)
        contact.phoneNumber!,
      if (contact.relationshipLabel.isNotEmpty) contact.relationshipLabel,
    ].join(' . ');

    final outline = Theme.of(context).colorScheme.outline;

    return ListTile(
      onTap: onTap,
      leading: ContactAvatar(
        photoPath: contact.photoUri,
        fallback: Text(_initials(contact.name)),
      ),
      title: Text(contact.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: detail.isEmpty
          ? null
          : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!contact.notificationsEnabled)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 18,
                color: outline,
              ),
            ),
          if (onLogInteraction != null)
            Tooltip(
              message: 'Log interaction',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onLogInteraction,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.edit_note, size: 24),
                      Text(
                        'Log',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
