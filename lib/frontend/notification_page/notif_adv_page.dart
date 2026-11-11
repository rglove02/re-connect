import 'package:flutter/material.dart';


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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Times')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'When are you usually free to call?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          for (final slot in _timeSlots) ...[
            SwitchListTile(
              secondary: Icon(slot.icon),
              title: Text(slot.label),
              subtitle: Text(slot.hours),
              value: _enabled[slot.label]!,
              onChanged: (value) =>
                  setState(() => _enabled[slot.label] = value),
            ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
