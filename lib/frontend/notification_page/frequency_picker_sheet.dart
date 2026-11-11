import 'package:flutter/material.dart';
import 'reminder_frequency.dart';

/// Shows a bottom componenent sheet listing every frequency and returns the one
/// the user taps.
///
/// Returns a Future, It completes with:
///  - the tapped frequency, or
///  - null if the user dismissed the sheet (tap outside / swipe down).
///
/// [current] is nullable (`ReminderFrequency?`) so later, if we implement
/// per-person override can pass null to mean "no override yet".
Future<ReminderFrequency?> showFrequencyPicker(
  BuildContext context, {
  required String title,
  ReminderFrequency? current,
}) {
  return showModalBottomSheet<ReminderFrequency>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      // Scrolls instead of overflowing on short screens.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                title,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            for (final frequency in ReminderFrequency.values)
              ListTile(
                title: Text(frequency.label),
                trailing: frequency == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheetContext, frequency),
              ),
          ],
        ),
      ),
    ),
  );
}
