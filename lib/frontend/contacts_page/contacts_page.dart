import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_connect/backend/contacts_providers.dart';
import '../../backend/contact_search.dart';
import '../../backend/contacts_repository.dart';
import 'contacts_form_page.dart';
import 'contacts_import_page.dart';
import 'widgets/contact_tile.dart';
import 'widgets/log_interaction_sheet.dart';
import 'contacts_details_page.dart';

class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key});

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

// The state for the ContactsPage widget, managing the import state and menu visibility.
class _ContactsPageState extends ConsumerState<ContactsPage> {
  bool _importing = false;
  bool _menuOpen = false;
  // Stores the currently selected relationship filter
  String? _selectedRelationship;

  final _searchController = TextEditingController();

  String _query = '';   // The current search text

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() { //clears the query
    _searchController.clear();
    setState(() => _query = '');
  }

  void _toggleMenu() => setState(() => _menuOpen = !_menuOpen);

  void _closeMenu() {
    if (_menuOpen) setState(() => _menuOpen = false);
  }

  ContactsRepository get _repo => ref.read(contactsRepositoryProvider);

  void _openForm([ContactEntity? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContactFormPage(existing: existing))
    );
  }

  // Confirms with the user before deleting a contact, returning true if confirmed.
  Future<bool> _confirmDeleteContact(ContactEntity contact) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${contact.name}?'),
        content: const Text(
          'This permanently removes the contact from RE:Connect. '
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
      )
    );
    return result == true;
  }

  // Initiates the import of contacts from the phone, updating the UI state accordingly.
  Future<void> _importFromPhone() async {
    setState(() => _importing = true);
    String? message;
    try {
      final phoneContacts = await _repo.loadPhoneContacts();

      if (!mounted) return;
      if (phoneContacts == null) {
        message = "Contacts permission was denied. Allow it in your phone's settings";
      } else {
        final importedIds = await _repo.importedNativeIds();
        if (!mounted) return;
        final chosen = await Navigator.push<List<NativeContactRecord>>(
          context,
          MaterialPageRoute(
            builder: (_) => ContactsImportPage(
              contacts: phoneContacts,
              alreadyImportedIds: importedIds,
            ),
          ),
        );
        if (chosen != null && chosen.isNotEmpty) {
          final count = await _repo.importSelected(chosen);
          message = "Imported $count contact${count == 1 ? '' : 's'} from your phone.";
        }
      }
    } catch (_) {
      message = "Couldn't import contacts. Please try again";
    }
    if (!mounted) {
      return;
    }
    setState(() => _importing = false);
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

    @override
    Widget build(BuildContext context) {
      final contactsAsync = ref.watch(contactsProvider);

      final relationshipTags = ref.watch(relationshipTagsProvider);

      // Show all contacts if the selected relationship no longer exists
      final selectedRelationship = relationshipTags.any(
        (tag) => tag.toLowerCase() == _selectedRelationship,
      ) ? _selectedRelationship : null;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Contacts'),
        ),
        floatingActionButton: _AddSpeedDial(
          open: _menuOpen,
          importing: _importing,
          onToggle: _toggleMenu,
          onCreate: () {
            _closeMenu();
            _openForm();
          },
          onImport: () {
            _closeMenu();
            _importFromPhone();
          },
        ),
        body: PopScope(
          canPop: !_menuOpen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _closeMenu();
          },
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: SearchBar(
                      controller: _searchController,
                      hintText: 'Search by name or phone number',
                      leading: const Icon(Icons.search),
                      elevation: const WidgetStatePropertyAll(0),
                      onChanged: (value) => setState(() => _query = value),
                      // Only show the clear button when there's text.
                      trailing: [
                        if (_query.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch,
                          ),
                      ],
                    )
                  ),

                  // Displays the available relationship filters
                  if (relationshipTags.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: selectedRelationship == null,
                            onSelected: (_) {
                              setState(() => _selectedRelationship = null);
                            },
                          ),
                          const SizedBox(width: 8),

                          // Creates a filter for each existing relationship tag
                          for (final tag in relationshipTags)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(tag),
                                selected: selectedRelationship == tag.toLowerCase(),
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedRelationship =
                                        selected ? tag.toLowerCase() : null;
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                    ),

                  Expanded(
                    child: contactsAsync.when(
                      data: (contacts) => _buildList(contacts, selectedRelationship),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, st) {
                        debugPrint('Failed to load contacts: $e\n$st');
                        return const Center(
                          child: Text('Something went wrong loading your contacts.'),
                        );
                      }
                    ),
                  )
                ],
              ),
              if (_menuOpen)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeMenu,
                  ),
                ),
            ],
          ),
        )
      );
    }

    // Builds the list of contacts, displaying an empty state if there are no contacts.
    Widget _buildList(List<ContactEntity> contacts, String? selectedRelationship) {
      if (contacts.isEmpty) {
        return _EmptyState(onImport: _importFromPhone, onAdd: _openForm);
      }

      // Filters contacts based on the selected relationship
      final byRelationship = selectedRelationship == null
          ? contacts
          : contacts.where((contact) {
              return contact.relationshipLabel.trim().toLowerCase()
                  == selectedRelationship;
            }).toList();

      final visible = searchContacts(byRelationship, _query);
      if (visible.isEmpty) {
        return _NoResults(query: _query.trim());
      }

      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: visible.length,
        itemBuilder: (context, i) {
          final contact = visible[i];
          return Dismissible(
            key: ValueKey(contact.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => _confirmDeleteContact(contact),
            onDismissed: (_) => _repo.deleteContact(contact.id),
            background: Container(
              color: Theme.of(context).colorScheme.error,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.onError,
              )
            ),
            child: ContactTile(
              contact: contact,
              onLogInteraction: () => showLogInteractionSheet(context, contact),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactDetailPage(
                      contactId: contact.id,
                    ),
                  ),
                );
              },
            )
          );
        },
      );
    }
}

/// Add button that expands into "Create contact" and "Import from phone".
class _AddSpeedDial extends StatelessWidget {
  const _AddSpeedDial({
    required this.open,
    required this.importing,
    required this.onToggle,
    required this.onCreate,
    required this.onImport,
  });

  final bool open;
  final bool importing;
  final VoidCallback onToggle;
  final VoidCallback onCreate;
  final VoidCallback onImport;

  static const _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _Option(
          visible: open,
          duration: _duration,
          label: 'Import from phone',
          heroTag: 'import_contacts_fab',
          icon: importing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.contact_phone_outlined),
          onPressed: importing ? null : onImport,
        ),
        const SizedBox(height: 12),
        _Option(
          visible: open,
          duration: _duration + const Duration(milliseconds: 60),
          label: 'Create contact',
          heroTag: 'create_contact_fab',
          icon: const Icon(Icons.person_add_alt_1),
          onPressed: onCreate,
        ),
        const SizedBox(height: 16),
        FloatingActionButton(
          heroTag: 'add_contact_fab',
          tooltip: open ? 'Close' : 'Add contact',
          onPressed: onToggle,
          child: AnimatedRotation(
            turns: open ? 0.125 : 0,
            duration: _duration,
            curve: Curves.easeOut,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}

// A widget that displays an empty state when there are no contacts, with options to import or add a contact.
class _Option extends StatelessWidget {
  const _Option({
    required this.visible,
    required this.duration,
    required this.label,
    required this.heroTag,
    required this.icon,
    required this.onPressed,
  });

  final bool visible;
  final Duration duration;
  final String label;
  final String heroTag;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.5),
        duration: duration,
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: duration,
          curve: Curves.easeOut,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: theme.colorScheme.surfaceContainerHigh,
                elevation: 2,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(label, style: theme.textTheme.labelLarge),
                ),
              ),
              const SizedBox(width: 12),
              FloatingActionButton.small(
                heroTag: heroTag,
                tooltip: label,
                onPressed: onPressed,
                child: icon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when contacts exist but none match the search. Separate from _EmptyState
class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 12),
            Text(
              'No results',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'No contacts match "$query".',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
    const _EmptyState({required this.onImport, required this.onAdd});

    final VoidCallback onAdd;
    final VoidCallback onImport;

    @override
    Widget build(BuildContext context) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                'No contacts yet',
                style: Theme.of(context).textTheme.titleMedium
              ),
              const SizedBox(height: 4),
              const Text(
                'Import the people you already know, or add someone new.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.contact_phone_outlined),
                label: const Text('Import from phone')
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add contact'),
              )
            ],
          )
        )
      );
    }
  }