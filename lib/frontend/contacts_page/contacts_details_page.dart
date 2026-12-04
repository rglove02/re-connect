
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_connect/backend/call_log/call_log_providers.dart';
import 'package:re_connect/models/reminder_interval.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../backend/interactions_providers.dart';
import 'contacts_form_page.dart';
import 'contacts_notes_page.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/interaction_history.dart';
import 'widgets/log_interaction_sheet.dart';
import '../../backend/reminders/due_date.dart';

class ContactDetailPage extends ConsumerWidget {
  const ContactDetailPage({
    super.key,
    required this.contactId,
  });

  final int contactId;

  // Opens the phone's dialer pre-filled with [number]. The user presses call themselves.
  Future<void> _callContact(BuildContext context, WidgetRef ref, String number) async {
    final messenger = ScaffoldMessenger.of(context);
    // Keep a leading + and the digits; drop spaces, dashes and brackets.
    final cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');

    var opened = false;
    try {
      opened = await launchUrl(
        Uri(scheme: 'tel', path: cleaned),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }

    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open the phone app.")),
      );
      return;
    }
    await ref.read(pendingCallTrackerProvider).remember(contactId);
  }

  static int _daysBetween(DateTime from, DateTime to) => DateUtils.dateOnly(
    to,
  ).difference(DateUtils.dateOnly(from)).inDays;

  String _lastContactText(DateTime? last) {
    if (last == null) return 'No contact logged yet';
    final days = _daysBetween(last, DateTime.now());
    if (days <= 0) return 'Last contact: today';
    if (days == 1) return 'Last contact: yesterday';
    return 'Last contact: $days days ago';
  }

  /// Matches the red dot on the home map: null when not overdue
  String? _overdueText(ContactEntity contact, DateTime? last) {
    if (!contact.notificationsEnabled) return null;
    final due = dueAt(
      lastContactedAt: last,
      createdAt: contact.createdAt,
      intervalMinutes: contact.reminderIntervalMinutes,
    );
    final now = DateTime.now();
    if (now.isBefore(due)) return null;
    final days = _daysBetween (due, now);
    if (days == 0) return 'Reminder due today';
    return 'Overdue by $days ${days == 1 ? 'day' : 'days'}';
  }

  /// Next reminder = last contact (or when the contact was added, if none
  /// logged yet) + the reminder frequency.
  String _nextReminderText(ContactEntity contact, DateTime? last) {
    if (!contact.notificationsEnabled) return 'Reminders off';
    if (ReminderInterval.isShort(contact.reminderIntervalMinutes)) {
      return 'Short-interval test reminders active';
    }
    final start = last ?? contact.createdAt;
    final due = DateTime(
      start.year,
      start.month,
      start.day + ReminderInterval.days(contact.reminderIntervalMinutes),
    );
    final days = _daysBetween(DateTime.now(), due);
    if (days < 0) {
      return 'Reminder overdue by ${-days} ${-days == 1 ? 'day' : 'days'}';
    }
    if (days == 0) return 'Reminder due today';
    if (days == 1) return 'Next reminder tomorrow';
    return 'Next reminder in $days days';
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
    final interactions =
        ref.watch(contactInteractionsProvider(contactId)).value ?? const [];
    DateTime? lastContact;
    for (final i in interactions) {
      if (lastContact == null || i.occurredAt.isAfter(lastContact)) {
        lastContact = i.occurredAt;
      }
    }

    // Only offer the call button when this contact has a saved number.
    String? callNumber;
    for (final item in contactsAsync.value ?? const <ContactEntity>[]) {
      if (item.id == contactId) {
        final phone = item.phoneNumber?.trim();
        if (phone != null && phone.isNotEmpty) callNumber = phone;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
      ),
      floatingActionButton: callNumber == null
          ? null
          : FloatingActionButton(
              tooltip: 'Call',
              onPressed: () => _callContact(context, ref, callNumber!),
              child: const Icon(Icons.call),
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
              // Extra room so the floating call button never covers the last section.
              20 + MediaQuery.viewPaddingOf(context).bottom + 72,
            ),
            children: [
              Center(
                child: ContactAvatar(
                  radius: 48,
                  photoPath: currentContact.photoUri,
                  fallback: const Icon(Icons.person_outline, size: 52),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                currentContact.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 4),

              Text(
                _lastContactText(lastContact),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),

              if (_overdueText(currentContact, lastContact) case final overdue?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    overdue,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
                        '${ReminderInterval.describe(currentContact.reminderIntervalMinutes)}'
                        '\n${_nextReminderText(currentContact, lastContact)}',
                      ),
                      isThreeLine: true,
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