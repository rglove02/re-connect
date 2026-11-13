import 'package:flutter/material.dart';
import '../../models/contact.dart';

// A widget that displays a contact's initials in a circular bubble, with optional tap handling and outline color.
class ContactBubble extends StatelessWidget {
  final Contact contact;
  final double size;
  final VoidCallback? onTap;
  final Color? outlineColor;

  const ContactBubble({
    super.key,
    required this.contact,
    this.size = 56,
    this.onTap,
    this.outlineColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = contact.initials;
    final outline = outlineColor;

    return Semantics(
      button: true,
      label: contact.tag == null ? contact.name : '${contact.name}, ${contact.tag}',
      excludeSemantics: true,
      child: Material(
        color: colors.secondaryContainer,
        shape: CircleBorder(
          side: outline == null
            ? BorderSide.none
            : BorderSide(color: outline, width: 3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Padding(
              padding: EdgeInsets.all(size * 0.2),
              child: FittedBox(
                child: initials.isEmpty
                  ? Icon(Icons.person_outline, color: colors.onSecondaryContainer)
                  : Text(
                    initials,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}