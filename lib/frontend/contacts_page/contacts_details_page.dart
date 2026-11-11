
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import 'contacts_form_page.dart';
import 'contacts_notes_page.dart';
import 'widgets/interaction_history.dart';
import 'widgets/log_interaction_sheet.dart';

class ContactDetailPage extends ConsumerWidget {
  const ContactDetailPage({
    super.key,
    required this.contactId,
  });

  final int contactId;

  String _frequencyText(int days) {
    if (days == 1) return 'Every day';
    if (days == 7) return 'Every week';
    if (days == 14) return 'Every 2 weeks';
    if (days == 30) return 'Every 30 days';
    return 'Every $days days';
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ContactEntity contact,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${contact.name}?'),
        content: const Text(
          'This permanently removes the contact from RE:Connect. '
          'It does not delete the contact from your phone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(contactsRepositoryProvider).deleteContact(contact.id);

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't delete this contact."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
      ),
      body: contactsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Could not load contact.')),
        data: (contacts) {
          ContactEntity? contact;

          for (final item in contacts) {
            if (item.id == contactId) {
              contact = item;
              break;
            }
          }

          if (contact == null) {
            return const Center(
              child: Text('Contact not found.'),
            );
          }

          final currentContact = contact;

          return ListView(
            // Add the system navigation bar inset so the last button can
            // scroll fully clear of it.
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              const CircleAvatar(
                radius: 48,
                child: Icon(Icons.person_outline, size: 52),
              ),

              const SizedBox(height: 12),

              Text(
                currentContact.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 8),

              if (currentContact.relationshipLabel.isNotEmpty)
                Center(
                  child: Chip(
                    label: Text(currentContact.relationshipLabel),
                  ),
                ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Contact Details',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    tooltip: 'Edit contact',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ContactFormPage(
                            existing: currentContact,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Name'),
                      subtitle: Text(currentContact.name),
                    ),

                    ListTile(
                      title: const Text('Phone'),
                      subtitle: Text(
                        currentContact.phoneNumber ?? 'Not provided',
                      ),
                    ),

                    ListTile(
                      title: const Text('Relationship'),
                      subtitle: Text(
                        currentContact.relationshipLabel.isEmpty
                            ? 'Not specified'
                            : currentContact.relationshipLabel,
                      ),
                    ),

                    ListTile(
                      title: const Text('Reminder Frequency'),
                      subtitle: Text(
                        _frequencyText(
                          currentContact.reminderFrequencyDays,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ContactFormPage(
                              existing: currentContact,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.add_comment_outlined),
                  label: const Text('Log Interaction'),
                  onPressed: () =>
                      showLogInteractionSheet(context, currentContact),
                ),
              ),

              const SizedBox(height: 24),

              InteractionHistory(
                contactId: currentContact.id,
                contactName: currentContact.name,
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    tooltip: currentContact.notes.isEmpty
                        ? 'Add notes'
                        : 'Edit notes',
                    icon: Icon(
                      currentContact.notes.isEmpty
                          ? Icons.add
                          : Icons.edit_outlined,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ContactNotesPage(
                            existing: currentContact,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      currentContact.notes.isEmpty
                          ? 'No notes added yet.'
                          : currentContact.notes,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: () => _delete(context, ref, currentContact),
                  child: const Text('Delete Contact'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}