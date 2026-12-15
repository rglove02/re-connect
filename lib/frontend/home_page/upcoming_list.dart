import 'package:flutter/material.dart';
import '../../models/reminder.dart';
import '../../models/birthday.dart';
import 'edge_fade.dart';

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
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: reminders.isEmpty
            ? Center(child: Text('Nothing coming up', style: textTheme.bodyMedium))
            : EdgeFade(
                top: false,
                left: false,
                right: false,
                child: ListView.builder(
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final outline = isBirthday ? colors.tertiary : colors.secondary;
    final date = MaterialLocalizations.of(context).formatShortMonthDay(reminder.date);
    final name = TextSpan(
      text: reminder.contactName,
      style: const TextStyle(fontWeight: FontWeight.w600),
    );

    return Card.outlined(
      color: colors.surfaceContainerLowest,
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: outline, width: 2),
      ),
      child: ListTile(
        visualDensity: VisualDensity.compact,
        leading: Icon(isBirthday ? Icons.cake_outlined : Icons.phone_in_talk_outlined),
        titleTextStyle: theme.textTheme.bodyLarge,
        title: Text.rich(
          TextSpan(
          children: isBirthday
            ? [name, TextSpan(text: Birthday.reminderSuffix(reminder.birthdayAge))]
            : [const TextSpan(text: 'Reach out to '), name],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          date,
          style: theme.textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        onTap: onTap,
      ),
    );
  }
}