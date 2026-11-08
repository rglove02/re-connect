import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/contact.dart';

//Turns a string into a number to save on every device and run
int stableSeed(String text) {
  var hash = 0;
  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

//Decides where each bubble goes on the canvas, returns center point
Map<String, Offset> layoutContacts(
  List<Contact> contacts,
  Size canvasSize, {
    required double bubbleSize,
}) {
  final center = Offset(canvasSize.width / 2, canvasSize.height / 2);
  const edgeMargin = 20.0;
  final maxDistance = canvasSize.shortestSide / 2 - bubbleSize / 2 - edgeMargin;

  final positions = <String, Offset>{};

  for (final contact in contacts) {
    final random = Random(stableSeed(contact.id));

    final direction = random.nextDouble() * 2 * pi;
    final distance = sqrt(random.nextDouble()) * maxDistance;

    positions[contact.id] = center +
      Offset(cos(direction) * distance, sin(direction) * distance);
  }

  return positions;
}
