import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../backend/contacts_providers.dart';
import '../../../backend/phone_contacts_service.dart';

// Lets user pick which phone contacts to add, then imports them
class ContactListStep extends ConsumerStatefulWidget {
  const ContactListStep({super.key, required this.onDone});

  final ValueChanged<int> onDone;

  @override
  ConsumerState<ContactListStep> createState() => _ContactListStepState();
}

class _ContactListStepState extends ConsumerState<ContactListStep> {
  List<NativeContactRecord>? _contacts;
  Set<String> _alreadyAdded = {};
  final Set<String> _selected = {};
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(contactsRepositoryProvider);
    final contacts = await repo.loadPhoneContacts() ?? [];
    final added = await repo.importedNativeIds();
    if (!mounted) return;
    setState(() {
      _contacts = [...contacts]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _alreadyAdded = added;
    });
  }

  List<NativeContactRecord> get _visible {
    final query = _query.trim().toLowerCase();
    final contacts = _contacts ?? [];
    if (query.isEmpty) return contacts;
    return contacts.where((c) => c.name.toLowerCase().contains(query)).toList();
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _toggleAll(List<NativeContactRecord> selectable, bool select) {
    setState(() {
      for (final contact in selectable) {
        if (select) {
          _selected.add(contact.nativeContactId);
        } else {
          _selected.remove(contact.nativeContactId);
        }
      }
    });
  }

  Future<void> _continue() async {
    setState(() => _saving = true);
    final chosen = _contacts!
        .where((c) => _selected.contains(c.nativeContactId))
        .toList();
    try {
      if (chosen.isNotEmpty) {
        await ref.read(contactsRepositoryProvider).importSelected(chosen);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't add those people. Please try again."),
        ),
      );
      return;
    }
    if (!mounted) return;
    widget.onDone(_alreadyAdded.length + chosen.length);
  }

  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contacts = _contacts;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            'assets/images/logo.svg',
            height: 36,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              'Who do you want to keep in touch with?',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You can always add more later.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SearchBar(
            hintText: 'Search contacts',
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: contacts == null
                ? const Center(child: CircularProgressIndicator())
                : contacts.isEmpty
                ? const Center(
                    child: Text(
                      'There are no contacts on this phone yet. You can add people by hand later.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : _buildList(),
          ),
          _buildBottomBar(theme),
        ],
      ),
    );
  }

  Widget _buildList() {
    final visible = _visible;
    if (visible.isEmpty) {
      return const Center(child: Text('No one matches your search.'));
    }
    final selectable = visible
        .where((c) => !_alreadyAdded.contains(c.nativeContactId))
        .toList();
    final selectedCount = selectable
        .where((c) => _selected.contains(c.nativeContactId))
        .length;

    // true = all ticked, false = none, null = some (show a dash)
    final bool? allValue = selectedCount == 0
        ? false
        : selectedCount == selectable.length
        ? true
        : null;

    return Column(
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          tristate: true,
          value: allValue,
          title: Text(
            _query.trim().isEmpty ? 'Select all' : 'Select all results',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          onChanged: selectable.isEmpty
              ? null
              : (_) => _toggleAll(selectable, allValue != true),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: visible.length,
            itemBuilder: (context, index) {
              final contact = visible[index];
              final id = contact.nativeContactId;
              final added = _alreadyAdded.contains(id);
              return CheckboxListTile(
                key: ValueKey(id),
                contentPadding: EdgeInsets.zero,
                secondary: CircleAvatar(child: Text(_initials(contact.name))),
                title: Text(
                  contact.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: added ? const Text('Already added') : null,
                value: added || _selected.contains(id),
                onChanged: added ? null : (_) => _toggle(id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    final count = _selected.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                count == 0
                    ? 'No one selected'
                    : '$count ${count == 1 ? 'person' : 'people'} selected',
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(140, 52)),
            onPressed: _saving || _contacts == null ? null : _continue,
            child: Text(count == 0 ? 'Skip for now' : 'Continue'),
          ),
        ],
      ),
    );
  }
}
