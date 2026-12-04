import 'dart:io';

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

    final label = [
      contact.name,
      if (contact.tag != null) contact.tag!,
      if (contact.isOverdue) 'overdue',
    ].join(', ');

    final photoPath = contact.photoPath;

    // Initials (or a person icon) shown when there is no photo
    final fallback = Padding(
      padding: EdgeInsets.all(size * 0.2),
      child: FittedBox(
        child: initials.isEmpty
            ? Icon(
                Icons.person_outline,
                color: colors.onSecondaryContainer,
              )
            : Text(
                initials,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.onSecondaryContainer,
                ),
              ),
      ),
    );

    // Overdue dot
    final dotSize = size * 0.25;
    final dotCentre = size * (0.5 + 0.5 * 0.7071);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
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
                child: photoPath != null
                    ? Image.file(
                        File(photoPath),
                        fit: BoxFit.cover,
                        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
                        errorBuilder: (_, _, _) => fallback,
                      )
                    : fallback,
              ),
            ),
          ),
          if (contact.isOverdue)
            Positioned(
              left: dotCentre - dotSize / 2,
              top: size - dotCentre - dotSize / 2,
              child: IgnorePointer(
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: colors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
