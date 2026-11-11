import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_connect/backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import 'contacts_form_page.dart';
import 'widgets/contact_tile.dart';
import 'widgets/log_interaction_sheet.dart';
import 'contacts_details_page.dart';

class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key});

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends ConsumerState<ContactsPage> {
  bool _importing = false;

  ContactsRepository get _repo => ref.read(contactsRepositoryProvider);

  void _openForm([ContactEntity? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContactFormPage(existing: existing))
    );
  }

  Future<bool> _confirmDeleteContact(ContactEntity contact) async {
    final result = await showDialog<bool>(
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
            child: const Text('Cancel')
          )
        ],
      )
    );
    return result == true;
  }

  Future<void> _importFromPhone() async {
    setState(() => _importing = true);
    String message;
    try {
      final result = await _repo.importFromPhone();
      message = result.permissionDenied ? "Contacts permission was denied. Allow it in your phone's settings" : "Imported ${result.count} contacts from your phone."; 
    } catch (_) {
      message = "Couldn't import contacts. Please try again";
    }
    if (!mounted) {
      return;
    }
    setState(() => _importing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

    @override
    Widget build(BuildContext context) {
      final contactsAsync = ref.watch(contactsProvider);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Contacts'),
          actions: [
            if (_importing)
              const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)
                ),
              )
            else
              IconButton(
                tooltip: 'Import from phone',
                icon: const Icon(Icons.contact_phone_outlined),
                onPressed: _importFromPhone,
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Add contact',
          onPressed: () => _openForm(),
          child: const Icon(Icons.add)
        ),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SearchBar(
                hintText: 'Search contacts',
                leading: Icon(Icons.search),
                elevation: WidgetStatePropertyAll(0),
              )
            ),

            Expanded(
              child: contactsAsync.when(
                data: _buildList,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Center(
                  child: Text('Something went wrong loading your contacts.'),
                )
              ),
            )
          ],
        )
      );
    }

    Widget _buildList(List<ContactEntity> contacts) {
      if (contacts.isEmpty) {
        return _EmptyState(onImport: _importFromPhone, onAdd: _openForm);
      }

      return ListView.builder(
        padding: EdgeInsets.only(bottom: 96),
        itemCount: contacts.length,
        itemBuilder: (context, i) {
          final contact = contacts[i];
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