import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/frontend/home_page/contact_layout.dart';
import 'package:re_connect/models/contact.dart';

void main() {
  const canvas = Size(600, 600);

  // Distance of each contacts spot from the center of the canvas
  Map<String, double> distances(List<Contact> contacts) {
    final positions = layoutContacts(
      contacts,
      canvas,
      bubbleSize: 56,
      floatDistance: 6,
    );
    final center = canvas.center(Offset.zero);
    return {
      for (final entry in positions.entries)
        entry.key: (entry.value - center).distance,
    };
  }

  test('people you talk to more sit closer to the center', () {
    final d = distances(const [
      Contact(id: '1', name: 'Rarely', recentCount: 1),
      Contact(id: '2', name: 'Often', recentCount: 8),
      Contact(id: '3', name: 'Sometimes', recentCount: 3),
    ]);

    expect(d['2']!, lessThan(d['3']!));
    expect(d['3']!, lessThan(d['1']!));
  });

  test('ties go to whoever you talked to most recently', () {
    final d = distances([
      Contact(
        id: '1',
        name: 'Last month',
        recentCount: 2,
        lastContactedAt: DateTime(2026, 11, 1),
      ),
      Contact(
        id: '2',
        name: 'Yesterday',
        recentCount: 2,
        lastContactedAt: DateTime(2026, 11, 30),
      ),
    ]);

    expect(d['2']!, lessThan(d['1']!));
  });
}