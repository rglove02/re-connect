
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;

import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../database/app_database.dart' show ContactsCompanion;

class ContactNotesPage extends ConsumerStatefulWidget {
  const ContactNotesPage({
    super.key,
    required this.existing,
  });

  final ContactEntity existing;

  @override
  ConsumerState<ContactNotesPage> createState() =>
      _ContactNotesPageState();
}

// A stateful widget that provides a form for editing the notes of an existing contact.
class _ContactNotesPageState extends ConsumerState<ContactNotesPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _notes;
  bool _saving = false;
  bool _allowPop = false;

  bool get _hasUnsavedChanges =>
      _notes.text != widget.existing.notes;

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController(text: widget.existing.notes);
    _notes.addListener(_onNotesChanged);
  }

  void _onNotesChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _confirmExit() async {
    if (_saving) return;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'Your changes have not been saved.',
        ),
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

    try {
      final db = ref.read(appDatabaseProvider);

      await db.contactsDao.updateById(
        widget.existing.id,
        ContactsCompanion(
          notes: Value(_notes.text.trim()),
        ),
      );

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
        const SnackBar(content: Text("Couldn't save notes.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop || (!_saving && !_hasUnsavedChanges),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowPop && !_saving) {
          _confirmExit();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Notes'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _notes,
                minLines: 5,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'What did you talk about?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Notes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}