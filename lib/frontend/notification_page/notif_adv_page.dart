import 'package:flutter/material.dart';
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

class NotifAdvPage extends StatefulWidget {
  const NotifAdvPage({super.key});

  @override
  State<NotifAdvPage> createState() => _NotifAdvPageState();
}

class _NotifAdvPageState extends State<NotifAdvPage> {
  final Map<String, bool> _enabled = {
    for (final slot in _timeSlots) slot.label: false,
  };

  // Editable copy of the mock data. Map.of makes a new, mutable map
  final Map<String, ReminderFrequency> _groupFrequency =
      Map.of(mockGroupFrequencies);

  Future<void> _editFrequency(String group, ReminderFrequency current) async {
    final picked = await showFrequencyPicker( //Freqeuncy component appears, waiting for selection or exit
      context,
      title: '$group reminders',
      current: current,
    );

    if (picked == null || !mounted) return; //nothing picked, or clicks away, return to state
    setState(() => _groupFrequency[group] = picked);
  }

  @override
  Widget build(BuildContext context) {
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
              for (final entry in _groupFrequency.entries)
                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: Text(entry.key),
                  subtitle: Text(entry.value.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editFrequency(entry.key, entry.value),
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
