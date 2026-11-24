import 'package:flutter/material.dart';

/// The kinds of interaction a user can log. 
/// [storageKey] is what gets saved in the database, so never change an existing key.
enum InteractionType {
  phoneCall('call', 'Call', Icons.phone_outlined),
  text('text', 'Text', Icons.textsms_outlined),
  inPerson('in_person', 'In person', Icons.people_outline),
  email('email', 'Email', Icons.email_outlined),
  socialMedia('social_media', 'Social media', Icons.public_outlined),
  other('other', 'Other', Icons.more_horiz);

  const InteractionType(this.storageKey, this.label, this.icon);

  final String storageKey;
  final String label;
  final IconData icon;

  /// Returns null for an unknown key.
  static InteractionType? fromStorageKey(String key) {
    for (final t in values) {
      if (t.storageKey == key) return t;
    }
    return null;
  }
}

// interactions between user and contacts, such as phone calls, texts, emails, social media interactions, or in-person meetings.
class Interaction {
  const Interaction({
    required this.id,
    required this.contactId,
    required this.type,
    required this.occurredAt,
    this.note,
  });

  final int id;
  final int contactId;
  final InteractionType type;
  final DateTime occurredAt;
  final String? note;
}
