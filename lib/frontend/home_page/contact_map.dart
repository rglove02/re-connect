import 'package:flutter/material.dart';
import '../../models/contact.dart';
import 'contact_bubble.dart';
import 'contact_layout.dart';

class ContactMap extends StatelessWidget {
  final List<Contact> contacts;
  final void Function(Contact contact)? onContactTapped;

  static const Size canvasSize = Size(900, 900);
  static const double bubbleSize = 56;

  const ContactMap({
    super.key,
    required this.contacts,
    this.onContactTapped,
  });

  @override 
  Widget build(BuildContext context) {
    final positions = layoutContacts(contacts, canvasSize, bubbleSize: bubbleSize);

    return SizedBox(
      width: canvasSize.width,
      height: canvasSize.height,
      child: Stack(
        children: [
          for (final contact in contacts)
            Positioned(
              left: positions[contact.id]!.dx - bubbleSize / 2,
              top: positions[contact.id]!.dy - bubbleSize / 2,
              child: ContactBubble(
                contact: contact,
                size: bubbleSize,
                onTap: () => onContactTapped?.call(contact),
              ),
            ),
        ],
      ),
    );
  }
}