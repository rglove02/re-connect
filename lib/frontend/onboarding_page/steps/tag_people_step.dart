import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../backend/contacts_providers.dart';
import '../../../backend/contacts_repository.dart';
import '../../../models/reminder_interval.dart';
import '../../home_page/mock_tags.dart';

// Lets the user put each person into one tag, one tag at a time
class TagPeopleStep extends ConsumerStatefulWidget {
  const TagPeopleStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<TagPeopleStep> createState() => _TagPeopleStepState();
}

class _TagPeopleStepState extends ConsumerState<TagPeopleStep> {
  List<ContactEntity>? _contacts;
  Map<String, int> _tagDays = {};
  final Map<int, String> _tagOf = {};
  String? _currentTag;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final contacts = await ref
        .read(contactsRepositoryProvider)
        .watchContacts()
        .first;
    final tagDays = await ref.read(relationshipTypesProvider.future);
    if (!mounted) return;
    setState(() {
      _tagDays = tagDays;
      _currentTag = tagDays.isEmpty ? null : tagDays.keys.first;
      _contacts = [...contacts]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      for (final contact in contacts) {
        _tagOf[contact.id] = _matchTag(contact.relationshipLabel);
      }
    });
  }

  String _matchTag(String label) {
    final wanted = label.trim().toLowerCase();
    for (final tag in _tagDays.keys) {
      if (tag.toLowerCase() == wanted) return tag;
    }
    return label.trim();
  }

  int _countIn(String tag) => _tagOf.values.where((t) => t == tag).length;

  int get _taggedCount => _tagOf.values.where((t) => t.isNotEmpty).length;

  void _toggle(ContactEntity contact) {
    final tag = _currentTag!;
    setState(() {
      _tagOf[contact.id] = _tagOf[contact.id] == tag ? '' : tag;
    });
  }

  Future<void> _continue() async {
    setState(() => _saving = true);
    final repo = ref.read(contactsRepositoryProvider);
    try {
      for (final contact in _contacts!) {
        final newTag = _tagOf[contact.id] ?? '';
        final oldTag = contact.relationshipLabel.trim();
        if (newTag.toLowerCase() == oldTag.toLowerCase()) continue;

        final days = _tagDays[newTag];
        await repo.updateContact(
          contact.id,
          ContactInput(
            name: contact.name,
            phoneNumber: contact.phoneNumber,
            relationshipLabel: newTag,
            notes: contact.notes,
            reminderIntervalMinutes: days == null
                ? contact.reminderIntervalMinutes
                : days * ReminderInterval.minutesPerDay,
            notificationsEnabled: contact.notificationsEnabled,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't save the tags. Please try again."),
        ),
      );
      return;
    }
    if (!mounted) return;
    widget.onDone();
  }

  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final contacts = _contacts;
    if (contacts == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tag = _currentTag;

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
            liveRegion: true,
            child: Text(
              tag == null ? 'Sort your contacts' : 'Who belongs in $tag?',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tick everyone in this group, then switch tags. Each person can be in one group.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final t in _tagDays.keys)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$t · ${_countIn(t)}'),
                      selected: t == tag,
                      side: BorderSide(
                        color:
                            mockTagColors[t.toLowerCase()] ??
                            colors.outlineVariant,
                        width: 2,
                      ),
                      onSelected: (_) => setState(() => _currentTag = t),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                final current = _tagOf[contact.id] ?? '';
                final inOther = current.isNotEmpty && current != tag;
                return CheckboxListTile(
                  key: ValueKey(contact.id),
                  contentPadding: EdgeInsets.zero,
                  secondary: CircleAvatar(child: Text(_initials(contact.name))),
                  title: Text(
                    contact.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: inOther ? Text('In $current · tick to move') : null,
                  value: current == tag,
                  onChanged: tag == null ? null : (_) => _toggle(contact),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      '$_taggedCount of ${contacts.length} tagged',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(140, 52),
                  ),
                  onPressed: _saving ? null : _continue,
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
