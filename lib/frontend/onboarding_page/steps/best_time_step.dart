import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../backend/reminders/notification_preferences.dart';
import '../../../backend/reminders/reminder_providers.dart';
import '../../../models/time_slot.dart';
import '../widgets/onboarding_scaffold.dart';

class BestTimeStep extends ConsumerStatefulWidget {
  const BestTimeStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<BestTimeStep> createState() => _BestTimeStepState();
}

class _BestTimeStepState extends ConsumerState<BestTimeStep> {
  NotificationSettings? _settings;
  Set<TimeSlot> _selected = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await ref
        .read(notificationPreferencesProvider)
        .loadSettings();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _selected = settings.slots.isEmpty
          ? {...TimeSlot.defaults}
          : {...settings.slots};
    });
  }

  void _toggle(TimeSlot slot) {
    setState(() {
      if (!_selected.remove(slot)) _selected.add(slot);
    });
  }

  Future<void> _continue() async {
    setState(() => _saving = true);
    await ref
        .read(notificationPreferencesProvider)
        .saveSettings(_settings!.copyWith(slots: {..._selected}));
    if (!mounted) return;
    widget.onDone();
  }

  Widget _card(TimeSlot slot) => _SlotCard(
    slot: slot,
    selected: _selected.contains(slot),
    onTap: () => _toggle(slot),
  );

  @override
  Widget build(BuildContext context) {
    final count = _selected.length;
    const slots = TimeSlot.values;

    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.schedule_outlined),
      title: 'When are you usually free to call?',
      body: count == 0
          ? 'Pick at least one time of day.'
          : 'Reminders will be spread across $count ${count == 1 ? 'time' : 'times'} of day. You can change this anytime in Settings.',
      primaryLabel: 'Continue',
      onPrimary: _settings == null || count == 0 || _saving ? null : _continue,
      child: _settings == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                for (var i = 0; i < slots.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _card(slots[i])),
                          const SizedBox(width: 12),
                          Expanded(child: _card(slots[i + 1])),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

// One tappable time-of-day card
class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final TimeSlot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      checked: selected,
      label: '${slot.label}, ${slot.hours}',
      excludeSemantics: true,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        color: selected
            ? colors.secondaryContainer
            : colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? colors.secondary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        slot.label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      size: 22,
                      color: selected
                          ? colors.onSecondaryContainer
                          : colors.outline,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(slot.hours, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
