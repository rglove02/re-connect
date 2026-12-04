import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../backend/contacts_providers.dart';
import '../../../backend/contacts_repository.dart';
import '../../../models/reminder_interval.dart';
import '../widgets/onboarding_scaffold.dart';

// Lets user choose how often to be reminded about each tag
class FrequencyStep extends ConsumerStatefulWidget {
  const FrequencyStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<FrequencyStep> createState() => _FrequencyStepState();
}

class _FrequencyStepState extends ConsumerState<FrequencyStep> {
  static const _choices = [3, 7, 14, 30, 60];

  Map<String, int>? _savedDays;
  final Map<String, int> _days = {};
  List<ContactEntity> _contacts = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tagDays = await ref.read(relationshipTypesProvider.future);
    final contacts = await ref
        .read(contactsRepositoryProvider)
        .watchContacts()
        .first;
    if (!mounted) return;
    setState(() {
      _savedDays = tagDays;
      _days.addAll(tagDays);
      _contacts = contacts;
    });
  }

  List<ContactEntity> _peopleIn(String tag) => _contacts
      .where(
        (c) => c.relationshipLabel.trim().toLowerCase() == tag.toLowerCase(),
      )
      .toList();

  static String _label(int days) => switch (days) {
    7 => 'Weekly',
    14 => 'Every 2 weeks',
    30 => 'Monthly',
    60 => 'Every 2 months',
    _ => 'Every $days days',
  };

  Future<void> _continue() async {
    setState(() => _saving = true);
    final db = ref.read(appDatabaseProvider);
    final repo = ref.read(contactsRepositoryProvider);
    try {
      for (final MapEntry(key: tag, value: days) in _days.entries) {
        if (days == _savedDays![tag]) continue;
        await db.updateRelationshipFrequency(tag, days);
        for (final contact in _peopleIn(tag)) {
          await repo.updateContact(
            contact.id,
            ContactInput(
              name: contact.name,
              phoneNumber: contact.phoneNumber,
              relationshipLabel: contact.relationshipLabel,
              notes: contact.notes,
              reminderIntervalMinutes: days * ReminderInterval.minutesPerDay,
              notificationsEnabled: contact.notificationsEnabled,
            ),
          );
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save. Please try again.")),
      );
      return;
    }
    if (!mounted) return;
    ref.invalidate(relationshipTypesProvider);
    widget.onDone();
  }

  Widget _tagRow(String tag, ThemeData theme) {
    final count = _peopleIn(tag).length;
    final chosen = _days[tag]!;
    final options = {..._choices, chosen}.toList()..sort();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: tag,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (count > 0)
                  TextSpan(
                    text: '  ·  $count ${count == 1 ? 'person' : 'people'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final days in options)
                ChoiceChip(
                  label: Text(_label(days)),
                  selected: chosen == days,
                  onSelected: (_) => setState(() => _days[tag] = days),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saved = _savedDays;

    final tags = saved == null ? <String>[] : saved.keys.toList()
      ..sort((a, b) {
        final byCount = _peopleIn(b).length.compareTo(_peopleIn(a).length);
        return byCount != 0
            ? byCount
            : a.toLowerCase().compareTo(b.toLowerCase());
      });

    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.event_repeat_outlined),
      title: 'How often do you want to reach out?',
      body: "We'll remind you when it's been this long since you last talked.",
      primaryLabel: 'Continue',
      onPrimary: saved == null || _saving ? null : _continue,
      secondaryLabel: 'Skip and use the defaults',
      onSecondary: _saving ? null : widget.onDone,
      child: saved == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final tag in tags) _tagRow(tag, theme)],
            ),
    );
  }
}
