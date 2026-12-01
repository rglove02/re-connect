import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_connect/models/reminder_interval.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../backend/reminders/reminder_providers.dart';

class ContactFormPage extends ConsumerStatefulWidget {
  const ContactFormPage({super.key, this.existing});

  final ContactEntity? existing;

  @override
  ConsumerState<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends ConsumerState<ContactFormPage> {
  int _reminderMinutes = ReminderInterval.defaultMinutes;

  // NEW: whether the user has explicitly chosen a frequency.
  // false = inherit from the relationship's default.
  // true  = override; keep this value even if the relationship changes.
  bool _frequencyTouched = false;

  static const _shortPresets = [2, 3, 4, 5];

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _label;
  late final TextEditingController _notes;
  late int _intervalMinutes;
  late bool _notificationsEnabled;

  bool _saving = false;
  bool _allowPop = false;

  // For _hasUnsavedChanges we now compare hasCustomReminder too.
  bool _hasCustomReminder(int defaultMinutes) =>
      _frequencyTouched && _intervalMinutes != defaultMinutes;

  bool get _hasUnsavedChanges {
    final c = widget.existing;

    return _name.text != (c?.name ?? '') ||
        _phone.text != (c?.phoneNumber ?? '') ||
        _label.text != (c?.relationshipLabel ?? '') ||
        _notes.text != (c?.notes ?? '') ||
        _intervalMinutes != (c?.reminderIntervalMinutes ?? ReminderInterval.defaultMinutes) ||
        _notificationsEnabled != (c?.notificationsEnabled ?? true) ||
        // NEW: also dirty when the override state flipped
        _frequencyTouched != (c?.hasCustomReminder ?? false);
  }

  ContactsRepository get _repo => ref.read(contactsRepositoryProvider);

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _name = TextEditingController(text: c?.name ?? '');
    _phone = TextEditingController(text: c?.phoneNumber ?? '');
    _label = TextEditingController(text: c?.relationshipLabel ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _intervalMinutes = c?.reminderIntervalMinutes ?? ReminderInterval.defaultMinutes;
    _notificationsEnabled = c?.notificationsEnabled ?? true;

    // NEW: seed the touched flag from the stored override.
    _frequencyTouched = c?.hasCustomReminder ?? false;

    _name.addListener(_onFieldChanged);
    _phone.addListener(_onFieldChanged);
    _label.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _label.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _confirmExit() async {
    if (_saving) return;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (discard == true && mounted) {
      setState(() => _allowPop = true);
      Navigator.pop(context);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);

    // NEW: compute whether this contact should be marked as overridden.
    // Look up the relationship's current default. If the relationship is
    // empty, fall back to the same default used by the form (14 days).
    final types = ref.read(relationshipTypesProvider).asData?.value ?? <String, int>{};
    final labelKey = _label.text.trim().toLowerCase();
    final defaultDays = types.entries
        .firstWhere(
          (e) => e.key.toLowerCase() == labelKey,
          orElse: () => const MapEntry('', 14),
        )
        .value;
    final defaultMinutes = defaultDays * ReminderInterval.minutesPerDay;

    // Override only if the user touched the field AND the value differs
    // from the relationship default. Touching back to the default means
    // "inherit" again.
    final hasCustom = _frequencyTouched && _intervalMinutes != defaultMinutes;

    final input = ContactInput(
      name: _name.text,
      phoneNumber: _phone.text,
      relationshipLabel: _label.text,
      notes: _notes.text,
      reminderIntervalMinutes: _intervalMinutes,
      notificationsEnabled: _notificationsEnabled,
      hasCustomReminder: hasCustom, // NEW
    );

    try {
      if (_isEditing) {
        await _repo.updateContact(widget.existing!.id, input);
      } else {
        await _repo.addContact(input);
      }

      if (_notificationsEnabled) {
        final notifications = ref.read(notificationServiceProvider);
        final scheduler = ref.read(reminderSchedulerProvider);
        await notifications.requestPermissions(
          needsExactTiming: ReminderInterval.isShort(_intervalMinutes),
        );
        unawaited(scheduler.sync());
      }
      if (mounted) {
        setState(() => _allowPop = true);
        Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save this contact.")),
      );
    }
  }

  Key _relationshipDropdownKey = UniqueKey();

  Future<void> _createRelationship() async {
    String name = '';
    int days = 14;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New relationship'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Relationship name'),
                onChanged: (value) => setDialogState(() => name = value.trim()),
              ),
              DropdownButtonFormField<int>(
                initialValue: days,
                decoration: const InputDecoration(labelText: 'Default reminder frequency'),
                items: [
                  for (final minutes in ReminderInterval.presets)
                    if (!ReminderInterval.isShort(minutes))
                      DropdownMenuItem(
                        value: ReminderInterval.days(minutes),
                        child: Text(ReminderInterval.chipLabel(minutes)),
                      ),
                ],
                onChanged: (value) => setDialogState(() => days = value ?? 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: name.isEmpty ? null : () => Navigator.pop(dialogContext, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (result != true || !mounted) return;
    try {
      final db = ref.read(appDatabaseProvider);
      await db.createRelationshipType(name, days);
      final types = await db.loadRelationshipTypes();
      if (!mounted) return;
      ref.invalidate(relationshipTypesProvider);
      final savedName = types.keys.firstWhere(
        (tag) => tag.toLowerCase() == name.toLowerCase(),
      );
      setState(() {
        _label.text = savedName;
        // NEW: only override the displayed interval if the user hasn't
        // explicitly chosen a custom frequency on this contact.
        if (!_frequencyTouched) {
          _intervalMinutes =
              types[savedName]! * ReminderInterval.minutesPerDay;
        }
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not create relationship.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fromPhone = widget.existing?.nativeContactId != null;
    final reminderOptions =
        {...ReminderInterval.presets, _intervalMinutes}.toList()..sort();

    final types = ref.watch(relationshipTypesProvider).asData?.value ?? <String, int>{};
    final availableTags = {
      for (final name in types.keys) name.toLowerCase(): name,
    };
    if (_label.text.trim().isNotEmpty) {
      availableTags.putIfAbsent(
        _label.text.trim().toLowerCase(),
        () => _label.text.trim(),
      );
    }

    return PopScope(
      canPop: _allowPop || (!_saving && !_hasUnsavedChanges),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowPop && !_saving) {
          _confirmExit();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit contact' : 'New contact'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: const OutlineInputBorder(),
                  helperText: fromPhone
                      ? "Imported from your phone. Re-importing will refresh the name and number"
                      : null,
                  helperMaxLines: 2,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return null;
                  }
                  final digitsOnly = v.replaceAll(RegExp(r'\D'), '');
                  if (!RegExp(r'^[+0-9()\s-]+$').hasMatch(v.trim())) {
                    return 'Please enter a valid phone number';
                  }
                  if (digitsOnly.length < 3) {
                    return 'Please enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: _relationshipDropdownKey,
                initialValue: _label.text.trim().toLowerCase(),
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Relationship',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: '', child: Text('No relationship')),
                  for (final entry in availableTags.entries)
                    DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('+ Create new relationship'),
                  ),
                ],
                onChanged: (value) async {
                  if (value == null) {
                    await _createRelationship();
                    if (mounted) {
                      setState(() => _relationshipDropdownKey = UniqueKey());
                    }
                    return;
                  }
                  setState(() {
                    _label.text = availableTags[value] ?? '';
                    // NEW: only auto-fill the interval when the contact
                    // hasn't overridden it.
                    if (!_frequencyTouched) {
                      final days = types[_label.text];
                      if (days != null) {
                        _intervalMinutes =
                            days * ReminderInterval.minutesPerDay;
                      }
                    }
                  });
                },
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reminders'),
                subtitle: const Text('Notify me to reach out to this person'),
                value: _notificationsEnabled,
                onChanged: (v) => setState(() => _notificationsEnabled = v),
              ),
              const SizedBox(height: 8),
              Text(
                'Remind me to reach out every',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              // NEW: show which mode is active so users understand the
              // difference between "inherited" and "custom".
              if (_notificationsEnabled) ...[
                const SizedBox(height: 4),
                Text(
                  _frequencyTouched
                      ? 'Custom frequency for this contact'
                      : (_label.text.trim().isEmpty
                          ? 'Using the default frequency'
                          : 'Using "${_label.text.trim()}" default'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in reminderOptions)
                    ChoiceChip(
                      label: Text(ReminderInterval.chipLabel(minutes)),
                      selected: _intervalMinutes == minutes,
                      onSelected: _notificationsEnabled
                          ? (_) => setState(() {
                                _intervalMinutes = minutes;
                                // NEW: any user pick = override.
                                _frequencyTouched = true;
                              })
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Short intervals for testing',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in _shortPresets)
                    ChoiceChip(
                      label: Text('$minutes min'),
                      selected: _intervalMinutes == minutes,
                      onSelected: _notificationsEnabled
                          ? (_) => setState(() {
                                _intervalMinutes = minutes;
                                // NEW: user pick = override.
                                _frequencyTouched = true;
                              })
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? "Save changes" : "Add contact"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}