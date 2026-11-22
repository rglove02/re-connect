import 'package:flutter/material.dart';
import '../../models/reminder.dart';

// A widget that displays a list of upcoming reminders, allowing for interaction with each reminder.
class UpcomingList extends StatelessWidget {
  final List<Reminder> reminders;
  final void Function(Reminder reminder)? onReminderTapped;
  
  const UpcomingList({
    super.key,
    required this.reminders,
    this.onReminderTapped,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'Upcoming (${reminders.length})',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: reminders.isEmpty
            ? Center(child: Text('Nothing coming up', style: textTheme.bodyMedium))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                itemCount: reminders.length,
                itemBuilder: (context, index) {
                  final reminder = reminders[index];
                  return _ReminderTile(
                    reminder: reminder,
                    onTap: () => onReminderTapped?.call(reminder),
                  );
                },
              ),
        ),
      ],
    );
  }
}

// A private widget that represents a single reminder tile in the UpcomingList, displaying the reminder's details and handling tap interactions.
class _ReminderTile extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback? onTap;

  const _ReminderTile({required this.reminder, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isBirthday = reminder.type == ReminderType.birthday;
    final colors = Theme.of(context).colorScheme;
    final background = isBirthday ? colors.tertiaryContainer : colors.secondaryContainer;
    final foreground = isBirthday ? colors.onTertiaryContainer : colors.onSecondaryContainer;
    final date = MaterialLocalizations.of(context).formatShortMonthDay(reminder.date);

    return Card.filled(
      color: background,
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        dense: true,
        iconColor: foreground,
        textColor: foreground,
        leading: Icon(isBirthday ? Icons.cake_outlined : Icons.phone_in_talk_outlined),
        title: Text(
          isBirthday
            ? "${reminder.contactName}'s birthday!"
            : 'Reach out to ${reminder.contactName}',
          maxLines :1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(date),
        onTap: onTap,
      ),
    );
  }
}