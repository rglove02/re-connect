import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../backend/interactions_providers.dart';
import '../../../models/interaction.dart';
import '../contacts_interactions_page.dart';
import 'log_interaction_sheet.dart';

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

  static String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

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

              final groups = groupInteractionsByDay(
                interactions.take(maxItems).toList(),
              );

              return Column(
                children: [
                  for (var i = 0; i < groups.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    InteractionDayGroup(
                      date: groups[i].key,
                      interactions: groups[i].value,
                      contactName: contactName,
                    ),
                  ],
                  if (interactions.length > maxItems) ...[
                    const Divider(height: 1),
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
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Groups [interactions] by local calendar day, newest day first and newest
/// interaction first within each day.
List<MapEntry<DateTime, List<Interaction>>> groupInteractionsByDay(
  List<Interaction> interactions,
) {
  final sorted = [...interactions]
    ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  final days = <DateTime, List<Interaction>>{};
  for (final i in sorted) {
    days.putIfAbsent(DateUtils.dateOnly(i.occurredAt), () => []).add(i);
  }
  return days.entries.toList();
}

/// One calendar day on the full interactions page: the date as a header, with
/// that day's interactions stacked beneath it.
class InteractionDayGroup extends StatelessWidget {
  const InteractionDayGroup({
    super.key,
    required this.date,
    required this.interactions,
    required this.contactName,
  });

  final DateTime date;
  final List<Interaction> interactions;
  final String contactName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  InteractionHistory.formatDate(date),
                  style: theme.textTheme.titleSmall,
                ),
                if (interactions.length > 1) ...[
                  const SizedBox(width: 6),
                  Text(
                    '${interactions.length} interactions',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ],
            ),
          ),
          for (final interaction in interactions)
            InkWell(
              onTap: () => showEditInteractionSheet(
                context,
                interaction: interaction,
                contactName: contactName,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(interaction.type.icon, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            interaction.source == InteractionSource.manual ? interaction.type.label : '${interaction.type.label} · ${interaction.source.label}',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (interaction.note?.isNotEmpty ?? false)
                            Text(
                              interaction.note!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat.jm().format(interaction.occurredAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
