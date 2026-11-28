import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/reminders/notification_preferences.dart';
import '../../backend/reminders/reminder_planner.dart';
import '../../backend/reminders/reminder_providers.dart';
import '../../models/time_slot.dart';
import 'frequency_picker_sheet.dart';
import 'reminder_frequency.dart';

IconData _iconFor(TimeSlot slot) => switch (slot) {
  TimeSlot.morning => Icons.wb_sunny_outlined,
  TimeSlot.afternoon => Icons.light_mode_outlined,
  TimeSlot.evening => Icons.wb_twilight,
  TimeSlot.night => Icons.bedtime_outlined,
};

class NotifAdvPage extends ConsumerStatefulWidget {
  const NotifAdvPage({super.key});

  @override
  ConsumerState<NotifAdvPage> createState() => _NotifAdvPageState();
}

class _NotifAdvPageState extends ConsumerState<NotifAdvPage>
    with WidgetsBindingObserver {
  // Null until the saved settings have loaded.
  NotificationSettings? _settings;
  bool _notificationsBlocked = false;

  // Default relationships cannot be deleted
  static const _defaultTypes = [
    'family',
    'friend',
    'acquaintance',
    'colleague',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The user may have changed the permission in the phone's settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  Future<void> _load() async {
    final settings =
        await ref.read(notificationPreferencesProvider).loadSettings();
    if (!mounted) return;
    setState(() => _settings = settings);
  }

  Future<void> _checkPermission() async {
    final notifications = ref.read(notificationServiceProvider);
    if (!notifications.isSupported) return;
    final allowed = await notifications.areNotificationsAllowed();
    if (!mounted) return;
    setState(() => _notificationsBlocked = !allowed);
  }

  // Saves the settings, then reschedules reminders to match them.
  Future<void> _save(NotificationSettings settings) async {
    setState(() => _settings = settings);

    final preferences = ref.read(notificationPreferencesProvider);
    final notifications = ref.read(notificationServiceProvider);
    final scheduler = ref.read(reminderSchedulerProvider);

    await preferences.saveSettings(settings);
    await notifications.requestPermissions();
    unawaited(scheduler.sync());
    if (mounted) await _checkPermission();
  }

  void _toggleSlot(TimeSlot slot, bool enabled) {
    final slots = {..._settings!.slots};
    enabled ? slots.add(slot) : slots.remove(slot);
    _save(_settings!.copyWith(slots: slots));
  }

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
      // So that a new relationship with the same name starts switched on.
      if (_settings?.isMuted(name) ?? false) {
        await _save(_settings!.withRelationship(name, enabled: true));
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete relationship.'),
        ),
      );
    }
  }

  // Asks first, since this cannot be undone.
  Future<void> _confirmReset() async {
    var deleteCustom = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Reset notification settings?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Time slots, limits and relationship reminders go back to '
                  'their defaults. Your contacts keep their own reminder '
                  'settings.',
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Delete relationships I created'),
                  subtitle: const Text(
                    'Contacts in them are kept, with no relationship',
                  ),
                  value: deleteCustom,
                  onChanged: (value) =>
                      setDialogState(() => deleteCustom = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    await _reset(deleteCustom: deleteCustom);
  }

  Future<void> _reset({required bool deleteCustom}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(appDatabaseProvider)
          .resetRelationshipTypes(deleteCustom: deleteCustom);
      if (!mounted) return;
      ref.invalidate(relationshipTypesProvider);
      await _save(const NotificationSettings());
      messenger.showSnackBar(
        const SnackBar(content: Text('Notification settings reset.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not reset settings.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(relationshipTypesProvider);
    final settings = _settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Times')),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              // Setting a padding replaces the automatic one, so add room
              // for the phone's navigation bar or home indicator.
              padding: EdgeInsets.only(
                bottom: 24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (_notificationsBlocked)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: _SectionCard(
                      children: [
                        ListTile(
                          leading: Icon(Icons.notifications_off_outlined),
                          title: Text('Notifications are off'),
                          subtitle: Text(
                            "Turn them on in your phone's settings to get reminders.",
                          ),
                        ),
                      ],
                    ),
                  ),
                const _SectionHeader('When are you usually free to call?'),
                _SectionCard(
                  children: [
                    for (final slot in TimeSlot.values)
                      SwitchListTile(
                        secondary: Icon(_iconFor(slot)),
                        title: Text(slot.label),
                        subtitle: Text(slot.hours),
                        value: settings.slots.contains(slot),
                        onChanged: (value) => _toggleSlot(slot, value),
                      ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    'Reminders arrive around these times, not to the minute. '
                    'With none selected, we use morning, afternoon and evening.',
                  ),
                ),
                const _SectionHeader('Max reminders per day'),
                _SectionCard(
                  children: [
                    _CountSlider(
                      icon: Icons.notifications_active_outlined,
                      title: 'Up to ${_reminders(settings.dailyLimit)}',
                      subtitle: 'Any extra move to the next day',
                      min: ReminderPlanner.minDailyLimit,
                      max: ReminderPlanner.maxDailyLimit,
                      value: settings.dailyLimit,
                      onChanged: (value) => setState(
                        () => _settings = settings.copyWith(dailyLimit: value),
                      ),
                      onChangeEnd: (value) =>
                          _save(settings.copyWith(dailyLimit: value)),
                    ),
                  ],
                ),
                const _SectionHeader('Max reminders at once'),
                _SectionCard(
                  children: [
                    _CountSlider(
                      icon: Icons.layers_outlined,
                      title: 'Up to ${_reminders(settings.perTime)} at a time',
                      subtitle: 'Fewer at once means more separate times',
                      min: ReminderPlanner.minPerTime,
                      max: ReminderPlanner.maxPerTime,
                      value: settings.perTime,
                      onChanged: (value) => setState(
                        () => _settings = settings.copyWith(perTime: value),
                      ),
                      onChangeEnd: (value) =>
                          _save(settings.copyWith(perTime: value)),
                    ),
                  ],
                ),
                const _SectionHeader('Relationship reminders'),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'Tap a relationship to change how often. Switching one off '
                    'stops reminders for everyone in it.',
                  ),
                ),
                _SectionCard(
                  children: [
                    if (groups.isLoading) const LinearProgressIndicator(),
                    if (groups.hasError) const ListTile(title: Text('Could not load relationships.')),
                    for (final entry in (groups.asData?.value ?? <String, int>{}).entries)
                      _RelationshipTile(
                        name: entry.key,
                        frequency: _frequencyFor(entry.value),
                        enabled: !settings.isMuted(entry.key),
                        onTap: () => _editFrequency(entry.key, _frequencyFor(entry.value)),
                        onToggle: (value) => _save(
                          settings.withRelationship(entry.key, enabled: value),
                        ),
                        // Only custom relationships can be deleted
                        onDelete: _defaultTypes.contains(entry.key.trim().toLowerCase())
                            ? null
                            : () => _deleteRelationship(entry.key),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: _confirmReset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset to defaults'),
                  ),
                ),
              ],
            ),
    );
  }
}

ReminderFrequency _frequencyFor(int days) => ReminderFrequency.values.firstWhere(
  (f) => f.days == days,
  orElse: () => ReminderFrequency.biWeekly,
);

/// One relationship: how often to remind, and whether to remind at all.
class _RelationshipTile extends StatelessWidget {
  const _RelationshipTile({
    required this.name,
    required this.frequency,
    required this.enabled,
    required this.onTap,
    required this.onToggle,
    this.onDelete,
  });

  final String name;
  final ReminderFrequency frequency;
  final bool enabled;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  /// Null if this relationship cannot be deleted.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.group_outlined),
      title: Text(name),
      subtitle: Text(enabled ? frequency.label : 'Reminders off'),
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete relationship',
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: onDelete,
            ),
          Switch(value: enabled, onChanged: onToggle),
        ],
      ),
    );
  }
}

String _reminders(int count) =>
    '$count ${count == 1 ? 'reminder' : 'reminders'}';

/// A whole-number slider with a title row above it.
class _CountSlider extends StatelessWidget {
  const _CountSlider({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int min;
  final int max;
  final int value;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
        ),
        Slider(
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          label: '$value',
          value: value.toDouble(),
          onChanged: (v) => onChanged(v.round()),
          onChangeEnd: (v) => onChangeEnd(v.round()),
        ),
      ],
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
