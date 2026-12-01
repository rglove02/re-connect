import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_connect/models/reminder_interval.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../backend/interactions_providers.dart';
import '../../backend/interactions_repository.dart';
import 'widgets/log_interaction_sheet.dart';

class ContactDetailPage extends ConsumerWidget {
  const ContactDetailPage({super.key, required this.contactId});

  final int contactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return contactsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Could not load contact: $e')),
      ),
      data: (contacts) {
        final contact = contacts.firstWhere(
          (c) => c.id == contactId,
          orElse: () => throw StateError('Contact $contactId disappeared'),
        );
        return _ContactDetailScaffold(contact: contact);
      },
    );
  }
}

class _ContactDetailScaffold extends ConsumerWidget {
  const _ContactDetailScaffold({required this.contact});

  final ContactEntity contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(contactsRepositoryProvider);
    final interactionsAsync = ref.watch(contactInteractionsProvider(contact.id));

    // NEW: is this contact using a custom frequency?
    final isCustom = contact.hasCustomReminder;
    final label = contact.relationshipLabel.trim();

    final frequencySubtitle = isCustom
        ? 'Custom frequency'
        : (label.isEmpty
            ? 'Using the default frequency'
            : 'Using "$label" default');

    return Scaffold(
      appBar: AppBar(
        title: Text(contact.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to ContactFormPage(existing: contact)
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // ── Frequency row ─────────────────────────────────────────────
          ListTile(
            leading: Icon(
              isCustom ? Icons.edit_calendar : Icons.link,
              color: isCustom
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
            ),
            title: Text(
              _formatFrequency(contact.reminderIntervalMinutes),
            ),
            subtitle: Text(frequencySubtitle),
            trailing: isCustom
                ? TextButton(
                    onPressed: () => _resetOverride(context, ref, repo),
                    child: const Text('Reset'),
                  )
                : const Icon(Icons.chevron_right),
            // NEW: tapping the row lets the user set a custom frequency.
            onTap: () => _pickFrequency(context, ref, repo),
          ),

          const Divider(),

          // ── Rest of the page (interactions, notes, etc.) ───────────────
          // Keep your existing sections here unchanged.
          interactionsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Could not load interactions: $e'),
            ),
            data: (interactions) => Column(
              children: [
                for (final interaction in interactions)
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(interaction.type.label),
                    subtitle: Text(interaction.occurredAt.toString()),
                  ),
              ],
            ),
          ),

          // Example action: log a new interaction
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Log interaction'),
              onPressed: () => showLogInteractionSheet(context, contact),
            ),
          ),
        ],
      ),
    );
  }

  // ── NEW: pick a new frequency and mark it as an override ─────────────
  Future<void> _pickFrequency(
    BuildContext context,
    WidgetRef ref,
    ContactsRepository repo,
  ) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Remind me every'),
        children: [
          for (final minutes in ReminderInterval.presets)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, minutes),
              child: Text(ReminderInterval.chipLabel(minutes)),
            ),
        ],
      ),
    );

    if (picked == null || picked == contact.reminderIntervalMinutes) {
      return;
    }

    // Route through the override method so hasCustomReminder becomes true.
    await repo.setReminderOverride(contact.id, picked);
    // No manual invalidate: contactsProvider is a StreamProvider and
    // Drift will emit the updated row automatically.
  }

  // ── NEW: reset to the relationship's current default ─────────────────
  Future<void> _resetOverride(
    BuildContext context,
    WidgetRef ref,
    ContactsRepository repo,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset frequency?'),
        content: Text(
          contact.relationshipLabel.trim().isEmpty
              ? 'This contact will go back to the default frequency.'
              : 'This contact will use the "${contact.relationshipLabel.trim()}" default again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await repo.clearReminderOverride(contact.id);
    // Again: stream rebuild handles the UI update.
  }

  String _formatFrequency(int minutes) {
    if (ReminderInterval.isShort(minutes)) {
      return 'Every $minutes minutes';
    }
    final days = ReminderInterval.days(minutes);
    return days == 1 ? 'Every day' : 'Every $days days';
  }
}