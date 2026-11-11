import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';

class ContactFormPage extends ConsumerStatefulWidget {
  const ContactFormPage({super.key, this.existing});

  final ContactEntity? existing;

  @override
  ConsumerState<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends ConsumerState<ContactFormPage> {
  static const _reminderPresets = [2, 3, 5, 7, 14, 30, 60];

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _label;
  late final TextEditingController _notes;
  late int _reminderDays;
  late bool _notificationsEnabled;
  
  bool _saving = false;
  bool _allowPop = false;

  bool get _hasUnsavedChanges {
    final c = widget.existing;

    return _name.text != (c?.name ?? '') ||
        _phone.text != (c?.phoneNumber ?? '') ||
        _label.text != (c?.relationshipLabel ?? '') ||
        _reminderDays != (c?.reminderFrequencyDays ?? 14) ||
        _notificationsEnabled != (c?.notificationsEnabled ?? true);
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
    _reminderDays = c?.reminderFrequencyDays ?? 14;
    _notificationsEnabled = c?.notificationsEnabled ?? true;
    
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
    final input = ContactInput(
      name: _name.text,
      phoneNumber: _phone.text,
      relationshipLabel: _label.text,
      notes: _notes.text,
      reminderFrequencyDays: _reminderDays,
      notificationsEnabled: _notificationsEnabled,
    );

    try {
      if (_isEditing) {
        await _repo.updateContact(widget.existing!.id, input);
      } else {
        await _repo.addContact(input);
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
        const SnackBar(content: Text("Couldn't save this contact."))
      );
    }
  }

  Future<void> _delete() async {
    final contact = widget.existing!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${contact.name}?'),
        content: const Text(
          'This permanently removes the contact from RE:Connect.'
          'It does not delete the contact from your phone.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete')
          )
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _repo.deleteContact(contact.id);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fromPhone = widget.existing?.nativeContactId != null;
    final reminderOptions = {..._reminderPresets, _reminderDays}.toList();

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
          actions: [
            if (_isEditing)
              IconButton(
                tooltip: 'Delete contact',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline))
          ],
        ),
        body: Form(
          key: _formKey,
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
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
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
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _label,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Relationship',
                  hintText: 'Friend, sister, coworker',
                  border: OutlineInputBorder()
                ),
              ),
              const SizedBox(height: 24),

              Text('Remind me to reach out every', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final days in reminderOptions)
                    ChoiceChip(
                      label: Text('$days days'),
                      selected: _reminderDays == days,
                      onSelected: (_) => setState(() => _reminderDays = days)
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reminder notifications'),
                value: _notificationsEnabled,
                onChanged: (v) => setState(() => _notificationsEnabled)
              ),
              const SizedBox(height: 8),
              // TextFormField(
              //   controller: _notes,
              //   minLines: 3,
              //   maxLines: 6,
              //   textCapitalization: TextCapitalization.sentences,
              //   decoration: const InputDecoration(
              //     labelText: "Notes",
              //     alignLabelWithHint: true,
              //     border: OutlineInputBorder(),
              //   ),
              // ),
              // const SizedBox(height: 24),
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