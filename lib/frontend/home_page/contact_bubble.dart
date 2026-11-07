import 'package:flutter/material.dart';
import '../../models/contact.dart';

class ContactBubble extends StatelessWidget {
  final Contact contact;
  final double size;
  final VoidCallback? onTap;

  const ContactBubble({
    super.key,
    required this.contact,
    this.size = 56,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = contact.initials;

    return Semantics(
      button: true,
      label: contact.name,
      excludeSemantics: true,
      child: Material(
        color: colors.secondaryContainer,
        shape: const CircleBorder(),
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