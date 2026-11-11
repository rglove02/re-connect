import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../backend/interactions_providers.dart';
import '../../../models/interaction.dart';
import '../contacts_interactions_page.dart';

/// Shows the [maxItems] most recent interactions for a contact, with a link
/// to the full list when there are more.
class InteractionHistory extends ConsumerWidget {
  const InteractionHistory({
    super.key,
    required this.contactId,
    required this.contactName,
    this.maxItems = 5,
  });

  final int contactId;
  final String contactName;
  final int maxItems;

  static String _formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final interactionsAsync = ref.watch(contactInteractionsProvider(contactId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recent interactions', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: interactionsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Could not load interactions.'),
            ),
            data: (interactions) {
              if (interactions.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No interactions logged yet.'),
                );
              }

              final recent = interactions.take(maxItems).toList();

              return Column(
                children: [
                  for (final interaction in recent)
                    InteractionRow(interaction: interaction),
                  if (interactions.length > maxItems)
                    ListTile(
                      title: Text('View all (${interactions.length})'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ContactInteractionsPage(
                            contactId: contactId,
                            contactName: contactName,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class InteractionRow extends StatelessWidget {
  const InteractionRow({super.key, required this.interaction});

  final Interaction interaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = interaction.note;

    return ListTile(
      leading: Icon(interaction.type.icon),
      // Date leads
      title: Text(
        InteractionHistory._formatDate(interaction.occurredAt),
        style: theme.textTheme.titleMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(interaction.type.label, style: theme.textTheme.bodySmall),
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(note),
          ],
        ],
      ),
      isThreeLine: note != null && note.isNotEmpty,
    );
  }
}
