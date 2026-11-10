import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/contact.dart';

// Tuning knobs
const double _extraPadding = 8;
const double _wobble = 6;
const double _goldenAngle = 2.39996; 
const double _spiralClosestPair = 1.6;

//Turns a string into a number to save on every device and run
int stableSeed(String text) {
  var hash = 0;
  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

// Smallest allowed distance between two bubble centres
double minGap(double bubbleSize, double floatDistance) =>
  bubbleSize + 2 * floatDistance + _extraPadding;

// Spiral spacing
double _spacing(double gap) => (gap + 2 * _wobble) / _spiralClosestPair;

// Canvas size depending on contact count
Size canvasSizeFor(
  int count, {
  required double bubbleSize,
  required double floatDistance,
}) {
  final gap = minGap(bubbleSize, floatDistance);
  final clusterRadius = _spacing(gap) * sqrt(count + 1);
  final side = 2 * (clusterRadius + gap);
  return Size(side, side);
}

//Decides where each bubble goes on the canvas, returns center point
Map<String, Offset> layoutContacts(
  List<Contact> contacts,
  Size canvasSize, {
    required double bubbleSize,
    required double floatDistance,
}) {
  final center = Offset(canvasSize.width / 2, canvasSize.height / 2);
  final spacing = _spacing(minGap(bubbleSize, floatDistance));

  // Decides order: earlier = closer to centre
  final orderKey = {
    for (final contact in contacts)
    contact.id: Random(stableSeed(contact.id)).nextDouble(),
  };
  final ordered = [...contacts]
    ..sort((a, b) => orderKey[a.id]!.compareTo(orderKey[b.id]!));
  
  // Walk the spiral, giving each contact the next spot
  final positions = <String, Offset>{};

  for (var n = 0; n < ordered.length; n++) {
    final angle = n * _goldenAngle;
    final distance = spacing * sqrt(n + 1);
    final spot = center + Offset(cos(angle) * distance, sin(angle) * distance);

    positions[ordered[n].id] = spot + _wobbleFor(ordered[n]);
  }
  return positions;
}

// Small fixed nudge per contact
Offset _wobbleFor(Contact contact) {
  final random = Random(stableSeed('${contact.id}-wobble'));
  final direction = random.nextDouble() * 2 * pi;
  final amount = random.nextDouble() * _wobble;
  return Offset(cos(direction) * amount, sin(direction) * amount);
}

Offset floatOffset(String id, double t, double floatDistance) {
  final random = Random(stableSeed('$id-float'));
  final phaseX = random.nextDouble() * 2 * pi;
  final phaseY = random.nextDouble() * 2 * pi;
  final swap = random.nextBool();

  final reach = floatDistance / sqrt2;
  final x = sin((swap ? 2 : 1) * t + phaseX) * reach;
  final y = sin((swap ? 1 : 2) * t + phaseY) * reach;
  return Offset(x, y);
}