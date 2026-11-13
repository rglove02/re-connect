import 'package:flutter/material.dart';


//up to change
enum InteractionType {
  phoneCall('Phone call', Icons.phone_outlined),
  text('Text', Icons.textsms_outlined),
  socialMedia('Social media', Icons.public_outlined),
  inPerson('In person', Icons.people_outline);

  const InteractionType(this.label, this.icon);

  final String label;
  final IconData icon;
}

// interactions between user and contacts, such as phone calls, texts, social media interactions, or in-person meetings.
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
