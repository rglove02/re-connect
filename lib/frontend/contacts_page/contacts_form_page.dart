import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_connect/models/reminder_interval.dart';
import 'package:drift/drift.dart' show Value;
import 'package:re_connect/models/birthday.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../backend/reminders/reminder_providers.dart';

class ContactFormPage extends ConsumerStatefulWidget {
  const ContactFormPage({super.key, this.existing});

  final ContactEntity? existing;

  @override
  ConsumerState<ContactFormPage> createState() => _ContactFormPageState();
}

// A stateful widget that provides a form for creating or editing a contact.
class _ContactFormPageState extends ConsumerState<ContactFormPage> {
  // static const _reminderPresets = [2, 3, 5, 7, 14, 30, 60];
  static const _shortPresets = [2, 3, 4, 5];

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _phone;
  String? _birthday;
  late final TextEditingController _label;
  late final TextEditingController _notes;
  late int _intervalMinutes;
  late bool _notificationsEnabled;

  // NEW: Tracks if the user explicitly changed the frequency
  bool _isFrequencyOverridden = false;

  bool _saving = false;
  bool _allowPop = false;

  bool get _hasUnsavedChanges {
    final c = widget.existing;

    return _name.text != (c?.name ?? '') ||
        _phone.text != (c?.phoneNumber ?? '') ||
        _birthday != c?.birthday ||
        _label.text != (c?.relationshipLabel ?? '') ||
        _intervalMinutes != (c?.reminderIntervalMinutes ?? ReminderInterval.defaultMinutes) ||
        _notificationsEnabled != (c?.notificationsEnabled ?? true) ||
        // NEW: Also check if the override status changed
        _isFrequencyOverridden != (c?.reminderIntervalOverrideMinutes != null);
  }

  ContactsRepository get _repo => ref.read(contactsRepositoryProvider);

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _name = TextEditingController(text: c?.name ?? '');
    _phone = TextEditingController(text: c?.phoneNumber ?? '');
    _birthday = c?.birthday;
    _label = TextEditingController(text: c?.relationshipLabel ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _intervalMinutes = c?.reminderIntervalMinutes ?? ReminderInterval.defaultMinutes;
    _notificationsEnabled = c?.notificationsEnabled ?? true;

    // NEW: Initialize override status based on existing contact data
    _isFrequencyOverridden = c?.reminderIntervalOverrideMinutes != null;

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

  // Imports a birthday from a previously imported phone contact.
  Future<void> _importBirthdayFromPhone() async {
    final nativeId = widget.existing?.nativeContactId;

    if (nativeId == null) return;

    try {
      final birthday = await _repo.loadBirthdayFromPhone(nativeId);

      if (!mounted || _saving || _birthday != null) return;

      if (birthday == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No birthday available from your phone contacts.'),
          ),
        );
        return;
      }

      setState(() {
        _birthday = birthday;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't import birthday."),
        ),
      );
    }
  }

  // Opens a birthday picker with an optional birth year.
  Future<void> _pickBirthday() async {
    int? selectedMonth;
    int? selectedDay;
    String yearText = '';

    // Preselect the existing birthday when editing.
    final existing = _birthday;

    if (existing != null && Birthday.isValid(existing)) {
      selectedMonth = Birthday.month(existing);
      selectedDay = Birthday.day(existing);
      yearText = Birthday.year(existing)?.toString() ?? '';
    }

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final daysInMonth = selectedMonth == null
              ? 0
              : Birthday.daysInMonth(selectedMonth!);

          final selectedYear = int.tryParse(yearText.trim());

          // The year is optional, but must be valid if entered.
          final yearIsValid = yearText.trim().isEmpty ||
              (RegExp(r'^\d{4}$').hasMatch(yearText.trim()) &&
                  selectedYear != null &&
                  selectedYear > 0 &&
                  selectedYear <= DateTime.now().year);

          final dateIsValid = selectedMonth != null &&
              selectedDay != null &&
              yearIsValid &&
              Birthday.isValidMonthDay(
                selectedMonth!,
                selectedDay!,
                year: selectedYear,
              );

          return AlertDialog(
            title: const Text('Select birthday'),
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<int>(
                        initialValue: selectedMonth,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Month',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (int month = 1; month <= 12; month++)
                            DropdownMenuItem(
                              value: month,
                              child: Text(Birthday.monthName(month)),
                            ),
                        ],
                        onChanged: (month) {
                          setDialogState(() {
                            selectedMonth = month;

                            if (month != null &&
                                selectedDay != null &&
                                selectedDay! > Birthday.daysInMonth(month)) {
                              selectedDay = null;
                            }
                          });
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(selectedMonth),
                        initialValue: selectedDay,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Day',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (int day = 1; day <= daysInMonth; day++)
                            DropdownMenuItem(
                              value: day,
                              child: Text('$day'),
                            ),
                        ],
                        onChanged: selectedMonth == null
                            ? null
                            : (day) {
                                setDialogState(() {
                                  selectedDay = day;
                                });
                              },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Optional birth year.
                TextFormField(
                  initialValue: yearText,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: 'Birth year (optional)',
                    hintText: 'YYYY',
                    border: const OutlineInputBorder(),
                    counterText: '',
                    errorText: yearIsValid
                        ? null
                        : 'Enter a valid birth year',
                  ),
                  onChanged: (value) {
                    setDialogState(() {
                      yearText = value;
                    });
                  },
                ),

                if (selectedMonth != null &&
                    selectedDay != null &&
                    yearIsValid &&
                    !dateIsValid)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Please enter a valid birthday.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),

              FilledButton(
                onPressed: !dateIsValid
                    ? null
                    : () {
                        final birthday = Birthday.fromMonthDay(
                          selectedMonth!,
                          selectedDay!,
                          year: selectedYear,
                        );

                        Navigator.pop(dialogContext, birthday);
                      },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _birthday = result;
    });
  }


  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    final input = ContactInput(
      name: _name.text,
      phoneNumber: _phone.text,
      birthday: _birthday == widget.existing?.birthday
        ? const Value.absent()
        : Value(_birthday),
      relationshipLabel: _label.text,
      notes: _notes.text,
      reminderIntervalMinutes: _intervalMinutes,
      // NEW: Pass the override value if they explicitly chose one
      reminderIntervalOverrideMinutes: _isFrequencyOverridden ? _intervalMinutes : null,
      notificationsEnabled: _notificationsEnabled
    );

    try {
      if (_isEditing) {
        await _repo.updateContact(widget.existing!.id, input);
      } else {
        await _repo.addContact(input);
      }

      if (!mounted) return;

      final preferences = ref.read(notificationPreferencesProvider);
      final notifications = ref.read(notificationServiceProvider);
      final scheduler = ref.read(reminderSchedulerProvider);

      final reachOutEnabled =
          _notificationsEnabled && await preferences.loadPushEnabled();

      final birthdayEnabled =
          _birthday != null && await preferences.loadBirthdayEnabled();

      if (reachOutEnabled || birthdayEnabled) {
        final needsExactTiming = reachOutEnabled &&
            ReminderInterval.isShort(_intervalMinutes);

        if (needsExactTiming || !await notifications.areNotificationsAllowed()) {
          await notifications.requestPermissions(
            needsExactTiming: needsExactTiming,
          );
        }
      }

      unawaited(scheduler.sync());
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
        const SnackBar(content: Text("Couldn't save this contact."))
      );
    }
  }

  // Create a saved relationship with its own default frequency.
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
                // Relationship defaults are whole days, so skip the short test intervals.
                items: [for (final minutes in ReminderInterval.presets)
                  if (!ReminderInterval.isShort(minutes))
                    DropdownMenuItem(
                      value: ReminderInterval.days(minutes),
                      child: Text(ReminderInterval.chipLabel(minutes)),
                    )],
                onChanged: (value) => setDialogState(() => days = value ?? 14),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            TextButton(onPressed: name.isEmpty ? null : () => Navigator.pop(dialogContext, true), child: const Text('Add')),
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
      final savedName = types.keys.firstWhere((tag) => tag.toLowerCase() == name.toLowerCase());
      setState(() {
        _label.text = savedName;
        _intervalMinutes = types[savedName]! * ReminderInterval.minutesPerDay;
        // NEW: Reset override when a new relationship is assigned
        _isFrequencyOverridden = false;
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not create relationship.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fromPhone = widget.existing?.nativeContactId != null;
    final reminderOptions = {...ReminderInterval.presets, _intervalMinutes}.toList()..sort();

    final types = ref.watch(relationshipTypesProvider).asData?.value ?? <String, int>{};
    final availableTags = {for (final name in types.keys) name.toLowerCase(): name};
    if (_label.text.trim().isNotEmpty) {
      availableTags.putIfAbsent(_label.text.trim().toLowerCase(), () => _label.text.trim());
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
          // Validates fields as soon as the user interacts with them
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
                  helperText: fromPhone ? "Imported from your phone. Re-importing will refresh the name and number" : null, helperMaxLines: 2
                ),
                validator: (v){
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                }
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder()
                ),
                // Validates that the phone number contains at least 3 digits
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

              InkWell(
                onTap: _saving ? null : _pickBirthday,
                borderRadius: BorderRadius.circular(4),
                child: InputDecorator(
                  isEmpty: _birthday == null,
                  decoration: InputDecoration(
                    labelText: 'Birthday',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.cake_outlined),
                    enabled: !_saving,
                    suffixIcon: _birthday == null
                        ? const Icon(Icons.calendar_month_outlined)
                        : IconButton(
                            tooltip: 'Remove birthday',
                            onPressed: _saving
                                ? null
                                : () {
                                    setState(() {
                                      _birthday = null;
                                    });
                                  },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                  child: Text(
                    _birthday == null
                        ? ''
                        : Birthday.format(_birthday!),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),

              if (fromPhone && _birthday == null)
                TextButton.icon(
                  onPressed: _saving ? null : _importBirthdayFromPhone,
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Import birthday from phone'),
                ),

              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: _relationshipDropdownKey,
                initialValue: _label.text.trim().toLowerCase(),
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Relationship', border: OutlineInputBorder()),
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
                    final days = types[_label.text];
                    if (days != null) {
                      _intervalMinutes = days * ReminderInterval.minutesPerDay;
                      // NEW: Reset override when a relationship is selected
                      _isFrequencyOverridden = false; 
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
                onChanged: (v) =>
                setState(() =>
                  _notificationsEnabled = v
                ),
              ),
              const SizedBox(height: 8),
              Text('Remind me to reach out every', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in reminderOptions)
                    ChoiceChip(
                      label: Text(ReminderInterval.chipLabel(minutes)),
                      selected: _intervalMinutes == minutes,
                      // NEW: Set override to true when tapped
                      onSelected: _notificationsEnabled ? (_) => setState(() {
                        _intervalMinutes = minutes;
                        _isFrequencyOverridden = true;
                      }) : null,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Short intervals for testing', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in _shortPresets) 
                    ChoiceChip(
                      label: Text('$minutes min'), selected: _intervalMinutes == minutes,
                      // NEW: Set override to true when tapped
                      onSelected: _notificationsEnabled ? (_) => setState(() {
                        _intervalMinutes = minutes;
                        _isFrequencyOverridden = true;
                      }) : null,
                    )
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_isEditing ? "Save changes" : "Add contact")
              )
            ],
          ),
        )
      )
    );
  }
}
