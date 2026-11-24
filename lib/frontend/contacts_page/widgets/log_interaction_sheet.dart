import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../backend/contacts_repository.dart';
import '../../../backend/interactions_providers.dart';
import '../../../backend/reminders/reminder_providers.dart';
import '../../../models/interaction.dart';

/// Opens the "Log interaction" form as a bottom sheet.
Future<void> showLogInteractionSheet(
  BuildContext context,
  ContactEntity contact,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => _LogInteractionSheet(contact: contact),
  );
}

// A bottom sheet that allows the user to log an interaction with a contact.
class _LogInteractionSheet extends ConsumerStatefulWidget {
  const _LogInteractionSheet({required this.contact});

  final ContactEntity contact;

  @override
  ConsumerState<_LogInteractionSheet> createState() =>
      _LogInteractionSheetState();
}

// The state for the _LogInteractionSheet widget, managing the interaction type, note, and saving state.
class _LogInteractionSheetState extends ConsumerState<_LogInteractionSheet> {
  InteractionType? _type;
  final _note = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;
  bool _showTypeError = false;

  // Speech-to-text (dictation) state.
  final SpeechToText _speech = SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  String _noteBeforeDictation = '';

  @override
  void dispose() {
    _speech.cancel();
    _note.dispose();
    super.dispose();
  }

  // Starts or stops dictation. Initialising asks for the mic permission the first time.
  Future<void> _toggleDictation() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }

    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          // 'done' / 'notListening' fire when recognition ends on its own (silence, timeout).
          if (mounted && (status == 'done' || status == 'notListening')) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!mounted) return;
      if (!_speechReady) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Voice input is unavailable. Check microphone permission.',
            ),
          ),
        );
        return;
      }
    }

    _noteBeforeDictation = _note.text.trim();
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (result) {
        final spoken = result.recognizedWords;
        final text = _noteBeforeDictation.isEmpty
            ? spoken
            : '$_noteBeforeDictation $spoken';
        _note.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        if (result.finalResult && mounted) {
          setState(() => _listening = false);
        }
      },
      listenOptions: SpeechListenOptions(
        partialResults: true,
        listenMode: ListenMode.dictation,
      ),
    );
  }

//Allow user to pick date if they want to.
  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  // Today keeps the exact current time; a past day uses the current time-of-day
  DateTime get _occurredAt {
    final now = DateTime.now();
    return DateTime(_date.year, _date.month, _date.day, now.hour, now.minute);
  }

  Future<void> _save() async {
    final type = _type;
    if (type == null) {
      setState(() => _showTypeError = true);
      return;
    }

    // Capture before the sheet closes (and before any await).
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final wasListening = _listening;
    setState(() {
      _saving = true;
      _listening = false;
    });
    if (wasListening) await _speech.stop();

    try {
      await ref
          .read(interactionsRepositoryProvider)
          .log(
            contactId: widget.contact.id,
            type: type,
            note: _note.text,
            occurredAt: _occurredAt,
          );
      unawaited(ref.read(reminderSchedulerProvider).sync());
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Interaction logged.')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't log this interaction.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      // useSafeArea on the sheet only covers the top; this keeps the button
      // clear of the system navigation bar (and drops to 0 when the keyboard
      // is open, since the keyboard inset is handled by the padding above).
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Log interaction with ${widget.contact.name}',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'How did you connect?',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 8),
              // Full width so the chips center within the sheet, not just their own box.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in InteractionType.values)
                      ChoiceChip(
                        avatar: Icon(type.icon, size: 18),
                        label: Text(type.label),
                        selected: _type == type,
                        onSelected: _saving
                            ? null
                            : (selected) => setState(() {
                                _type = selected ? type : null;
                                if (selected) _showTypeError = false;
                              }),
                      ),
                  ],
                ),
              ),
              if (_showTypeError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      'Please select how you connected.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'When did this happen?',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(
                    DateUtils.isSameDay(_date, DateTime.now())
                        ? 'Today'
                        : DateFormat('d MMM yyyy').format(_date),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _note,
                enabled: !_saving,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Add a note (optional)',
                  hintText: _listening
                      ? 'Listening...'
                      : 'Type, or tap the mic to dictate.',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _listening ? 'Stop dictation' : 'Dictate note',
                    icon: Icon(_listening ? Icons.mic : Icons.mic_none),
                    color: _listening ? theme.colorScheme.error : null,
                    onPressed: _saving ? null : _toggleDictation,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Interaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
