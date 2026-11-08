import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/contact.dart';
import 'contact_bubble.dart';
import 'contact_layout.dart';

class ContactMap extends StatefulWidget {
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
  State<ContactMap> createState() => _ContactMapState();
}  

class _ContactMapState extends State<ContactMap> {
  final _transform = TransformationController();
  bool _hasCentered = false;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  // Moves view so middle of canvas is in middle of screen
  void _centerView(Size canvas, Size viewport) {
    final dx = (canvas.width - viewport.width) / 2;
    final dy = (canvas.height - viewport.height) / 2;
    _transform.value = Matrix4.translationValues(-dx, -dy, 0);
  }

  @override
  Widget build (BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;

        //Never smaller than visible area
        final canvas = Size(
          max(ContactMap.canvasSize.width, viewport.width),
          max(ContactMap.canvasSize.height, viewport.height),
        );

        if (!_hasCentered) {
          _centerView(canvas, viewport);
          _hasCentered = true;
        }

        final positions = layoutContacts(
          widget.contacts,
          canvas,
          bubbleSize: ContactMap.bubbleSize,
        );

        return InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          scaleEnabled: false,
          child: SizedBox(
            width: canvas.width,
            height: canvas.height,
            child: Stack(
              children: [
                for (final contact in widget.contacts)
                  Positioned(
                    left: positions[contact.id]!.dx - ContactMap.bubbleSize / 2,
                    top: positions[contact.id]!.dy - ContactMap.bubbleSize / 2,
                    child: ContactBubble(
                      contact: contact,
                      size: ContactMap.bubbleSize,
                      onTap: () => widget.onContactTapped?.call(contact),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}