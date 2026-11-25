import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/interactions_providers.dart';
import 'widgets/interaction_history.dart';

///scrollable list of all interaction logged for a contact.
class ContactInteractionsPage extends ConsumerWidget {
  const ContactInteractionsPage({
    super.key,
    required this.contactId,
    required this.contactName,
  });

  final int contactId;
  final String contactName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interactionsAsync = ref.watch(contactInteractionsProvider(contactId));

    return Scaffold(
      appBar: AppBar(title: Text('Interactions with $contactName')),
      body: interactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Could not load interactions.')),
        data: (interactions) {
          if (interactions.isEmpty) {
            return const Center(child: Text('No interactions logged yet.'));
          }

          final groups = groupInteractionsByDay(interactions);

          return ListView.separated(
            padding: EdgeInsets.only(
              bottom: 16 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            itemCount: groups.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => InteractionDayGroup(
              date: groups[i].key,
              interactions: groups[i].value,
              contactName: contactName,
            ),
          );
        },
      ),
    );
  }
}
