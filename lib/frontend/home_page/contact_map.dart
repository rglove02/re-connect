import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/contact.dart';
import 'contact_bubble.dart';
import 'contact_layout.dart';
import 'edge_fade.dart';

// A widget that displays a map of contacts as floating bubbles, allowing for interaction and dynamic layout.
class ContactMap extends StatefulWidget {
  final List<Contact> contacts;
  final void Function(Contact contact)? onContactTapped;
  final Map<String, Color> tagColors;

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
class _ContactMapState extends State<ContactMap> with TickerProviderStateMixin {
  final _transform = TransformationController();
  Size? _centeredFor;
  Size? _centeredCanvas;

  late final AnimationController _float;
  late final AnimationController _recentre;
  Animation<Matrix4>? _recentreMove;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _recentre =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 400),
        )..addListener(() {
          final move = _recentreMove;
          if (move != null) _transform.value = move.value;
        });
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
    _recentre.dispose();
    _transform.dispose();
    super.dispose();
  }

  // Where the view sits when the middle of the canvas is in the middle of the screen
  Matrix4 _centredMatrix(Size canvas, Size viewport) {
    final dx = (canvas.width - viewport.width) / 2;
    final dy = (canvas.height - viewport.height) / 2;
    return Matrix4.translationValues(-dx, -dy, 0);
  }

  bool _isOffCentre(Matrix4 current) {
    final canvas = _centeredCanvas;
    final viewport = _centeredFor;
    if (canvas == null || viewport == null) return false;
    final target = _centredMatrix(canvas, viewport).getTranslation();
    return (current.getTranslation() - target).length > 24;
  }

  // Jumps straight to the centre (first load and screen size changes)
  void _centerView(Size canvas, Size viewport) {
    _transform.value = _centredMatrix(canvas, viewport);
  }

  // Glides back to the center (reset button)
  void _animateToCentre() {
    final canvas = _centeredCanvas;
    final viewport = _centeredFor;
    if (canvas == null || viewport == null) return;

    final target = _centredMatrix(canvas, viewport);
    if (MediaQuery.of(context).disableAnimations) {
      _transform.value = target;
      return;
    }
    _recentreMove = Matrix4Tween(
      begin: _transform.value.clone(),
      end: target,
    ).animate(CurvedAnimation(parent: _recentre, curve: Curves.easeOutCubic));
    _recentre.forward(from: 0);
  }

  // Returns a widget that positions a contact bubble at a given spot with a floating effect based on time.
  Widget _floatingBubble(
    Contact contact,
    Offset spot,
    double t,
    Widget bubble,
  ) {
    final drift = floatOffset(contact.id, t, ContactMap.floatDistance);
    return Positioned(
      left: spot.dx + drift.dx - ContactMap.bubbleSize / 2,
      top: spot.dy + drift.dy - ContactMap.bubbleSize / 2,
      child: bubble,
    );
  }

  // Builds the widget tree for the ContactMap, including layout calculations and interactive viewer setup.
  @override
  Widget build(BuildContext context) {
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
              outlineColor: contact.tag == null
                  ? null
                  : widget.tagColors[contact.tag!.toLowerCase()] ??
                        Theme.of(context).colorScheme.outline,
            ),
        };

        return Stack(
          children: [
            EdgeFade(
              child: InteractiveViewer(
                transformationController: _transform,
                constrained: false,
                scaleEnabled: false,
                // Dragging cancels a glide that's still running
                onInteractionStart: (_) => _recentre.stop(),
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
                            _floatingBubble(
                              contact,
                              positions[contact.id]!,
                              t,
                              bubbles[contact.id]!,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: ValueListenableBuilder<Matrix4>(
                valueListenable: _transform,
                builder: (context, matrix, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: _isOffCentre(matrix)
                      ? FloatingActionButton.small(
                          key: const ValueKey('recentre'),
                          heroTag: null,
                          tooltip: 'Re-centre map',
                          onPressed: _animateToCentre,
                          child: const Icon(Icons.center_focus_strong_outlined),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
