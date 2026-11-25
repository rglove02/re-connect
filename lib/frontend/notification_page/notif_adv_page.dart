import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/contacts_providers.dart';
import 'frequency_picker_sheet.dart';
import 'reminder_frequency.dart';

class _TimeSlot { //Timeslot data class
  const _TimeSlot(this.label, this.hours, this.icon);

  final String label;
  final String hours;
  final IconData icon;
}

//timeslots available
const _timeSlots = [
  _TimeSlot('Morning', '6 AM – 12 PM', Icons.wb_sunny_outlined), //morning
  _TimeSlot('Afternoon', '12 PM – 5 PM', Icons.light_mode_outlined), //aft
  _TimeSlot('Evening', '5 PM – 9 PM', Icons.wb_twilight), //evening
  _TimeSlot('Night', '9 PM – 6 AM', Icons.bedtime_outlined), //night
];

class NotifAdvPage extends ConsumerStatefulWidget {
  const NotifAdvPage({super.key});

  @override
  ConsumerState<NotifAdvPage> createState() => _NotifAdvPageState();
}

class _NotifAdvPageState extends ConsumerState<NotifAdvPage> {
  final Map<String, bool> _enabled = {
    for (final slot in _timeSlots) slot.label: false,
  };

  // Default relationships cannot be deleted
  static const _defaultTypes = [
    'family',
    'friend',
    'acquaintance',
    'colleague',
  ];

  Future<void> _editFrequency(String group, ReminderFrequency current) async {
    final picked = await showFrequencyPicker( //Freqeuncy component appears, waiting for selection or exit
      context,
      title: '$group reminders',
      current: current,
    );

    if (picked == null || !mounted) return; //nothing picked, or clicks away, return to state
    try {
      await ref.read(appDatabaseProvider).updateRelationshipFrequency(group, picked.days);
      if (mounted) ref.invalidate(relationshipTypesProvider);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not update frequency.')));
    }
  }

  // Allows users to delete custom relationship types
  Future<void> _deleteRelationship(String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text(
          'This will remove the relationship type from RE:Connect '
          'and clear it from any contacts assigned to it. '
          'The contacts themselves will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(appDatabaseProvider)
          .deleteRelationshipType(name);

      if (!mounted) return;

      ref.invalidate(relationshipTypesProvider);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete relationship.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(relationshipTypesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Times')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const _SectionHeader('When are you usually free to call?'),
          _SectionCard(
            children: [
              for (final slot in _timeSlots)
                SwitchListTile(
                  secondary: Icon(slot.icon),
                  title: Text(slot.label),
                  subtitle: Text(slot.hours),
                  value: _enabled[slot.label]!,
                  onChanged: (value) =>
                      setState(() => _enabled[slot.label] = value),
                ),
            ],
          ),
          const _SectionHeader('How often should we remind you?'),
          _SectionCard(
            children: [
              if (groups.isLoading) const LinearProgressIndicator(),
              if (groups.hasError) const ListTile(title: Text('Could not load relationships.')),
              for (final entry in (groups.asData?.value ?? <String, int>{}).entries)
                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: Text(entry.key),
                  subtitle: Text(ReminderFrequency.values.firstWhere((f) => f.days == entry.value, orElse: () => ReminderFrequency.biWeekly).label),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Only custom relationships can be deleted
                      if (!_defaultTypes.contains(entry.key.trim().toLowerCase()))
                        IconButton(
                          tooltip: 'Delete relationship',
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          onPressed: () => _deleteRelationship(entry.key),
                        ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),

                  onTap: () => _editFrequency(entry.key, ReminderFrequency.values.firstWhere((f) => f.days == entry.value, orElse: () => ReminderFrequency.biWeekly)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

//styling of header sections
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// cards holds rows of frequencies
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            children[i],
          ],
        ],
      ),
    );
  }
}
