import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/contact.dart';
import 'contact_bubble.dart';
import 'contact_layout.dart';

// A widget that displays a map of contacts as floating bubbles, allowing for interaction and dynamic layout.
class ContactMap extends StatefulWidget {
  final List<Contact> contacts;
  final void Function(Contact contact)? onContactTapped;
  final Map<String,Color> tagColors;

  static const double bubbleSize = 56;
  static const double floatDistance = 6;

  const ContactMap({
    super.key,
    required this.contacts,
    this.onContactTapped,
    this.tagColors = const {},
  });

  @override 
  State<ContactMap> createState() => _ContactMapState();
}  

// The state for the ContactMap widget, managing the transformation and floating animation of contact bubbles.
class _ContactMapState extends State<ContactMap> with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  Size? _centeredFor;
  Size? _centeredCanvas;

  late final AnimationController _float;
  
  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
  }

  // Ensures that the floating animation is paused when animations are disabled in the system settings.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _transform.dispose();
    super.dispose();
  }

  // Moves view so middle of canvas is in middle of screen
  void _centerView(Size canvas, Size viewport) {
    final dx = (canvas.width - viewport.width) / 2;
    final dy = (canvas.height - viewport.height) / 2;
    _transform.value = Matrix4.translationValues(-dx, -dy, 0);
  }

  // Returns a widget that positions a contact bubble at a given spot with a floating effect based on time.
  Widget _floatingBubble(Contact contact, Offset spot, double t, Widget bubble) {
    final drift = floatOffset(contact.id, t, ContactMap.floatDistance);
    return Positioned(
      left: spot.dx + drift.dx - ContactMap.bubbleSize / 2,
      top: spot.dy + drift.dy - ContactMap.bubbleSize / 2,
      child: bubble,
    );
  }

  // Builds the widget tree for the ContactMap, including layout calculations and interactive viewer setup.
  @override
  Widget build (BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;

        //Never smaller than visible area
        final needed = canvasSizeFor(
          widget.contacts.length,
          bubbleSize: ContactMap.bubbleSize,
          floatDistance: ContactMap.floatDistance,
        );
        final canvas = Size(
          max(needed.width, viewport.width),
          max(needed.height, viewport.height),
        );

        if (viewport != _centeredFor || canvas != _centeredCanvas) {
          final isFirstTime = _centeredFor == null;
          _centeredFor = viewport;
          _centeredCanvas = canvas;

          if (isFirstTime) {
            _centerView(canvas, viewport);
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _centerView(canvas, viewport);
            });
          }
        }

        final positions = layoutContacts(
          widget.contacts,
          canvas,
          bubbleSize: ContactMap.bubbleSize,
          floatDistance: ContactMap.floatDistance,
        );


         final bubbles = {
          for (final contact in widget.contacts)
          contact.id: ContactBubble(
            contact: contact,
            size: ContactMap.bubbleSize,
            onTap: () => widget.onContactTapped?.call(contact),
            outlineColor: widget.tagColors[contact.tag?.toLowerCase()],
          ),
         };

         return InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          scaleEnabled: false,
          child: SizedBox(
            width: canvas.width,
            height: canvas.height,
            child: AnimatedBuilder(
              animation: _float,
              builder: (context, _) {
                final t = _float.value * 2 * pi;
                return Stack(
                  children: [
                    for (final contact in widget.contacts)
                    _floatingBubble(contact, positions[contact.id]!, t, bubbles[contact.id]!),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}