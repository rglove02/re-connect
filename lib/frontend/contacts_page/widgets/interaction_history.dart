import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../backend/interactions_providers.dart';
import '../../../models/interaction.dart';

/// Shows the [maxItems] most recent interactions for a contact.
class InteractionHistory extends ConsumerWidget {
  const InteractionHistory({
    super.key,
    required this.contactId,
    this.maxItems = 5,
  });

  final int contactId;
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
                    _InteractionRow(interaction: interaction),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _InteractionRow extends StatelessWidget {
  const _InteractionRow({required this.interaction});

  final Interaction interaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = interaction.note;

    return ListTile(
      leading: Icon(interaction.type.icon),
      title: Text(interaction.type.label),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            InteractionHistory._formatDate(interaction.occurredAt),
            style: theme.textTheme.bodySmall,
          ),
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
