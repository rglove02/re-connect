import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../backend/contacts_providers.dart';
import '../../home_page/mock_tags.dart';
import '../widgets/new_tag_dialog.dart';
import '../widgets/onboarding_scaffold.dart';

// Shows the tags, lets the user add their own, then asks whether to sort people now
class TagNowStep extends ConsumerWidget {
  const TagNowStep({super.key, required this.onAnswered});

  final ValueChanged<bool> onAnswered;

  Future<void> _addTag(
    BuildContext context,
    WidgetRef ref,
    List<String> tags,
  ) async {
    final name = await showNewTagDialog(
      context,
      existing: {for (final tag in tags) tag.toLowerCase()},
    );
    if (name == null) return;
    await ref.read(appDatabaseProvider).createRelationshipType(name, 14);
    ref.invalidate(relationshipTypesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final tags =
        ref.watch(relationshipTypesProvider).asData?.value.keys.toList() ?? [];

    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.label_outline),
      title: 'Sort your contacts into groups now?',
      body: 'Each tag gets its own reminder frequency, like weekly for family and monthly for friends. You can change these anytime.',
      primaryLabel: 'Tag now',
      onPrimary: () => onAnswered(true),
      secondaryLabel: 'Do it later',
      onSecondary: () => onAnswered(false),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tag in tags)
            Chip(
              label: Text(tag),
              backgroundColor: colors.surfaceContainerLowest,
              side: BorderSide(
                color:
                    mockTagColors[tag.toLowerCase()] ?? colors.outlineVariant,
                width: 2,
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add),
            label: const Text('Add tag'),
            onPressed: () => _addTag(context, ref, tags),
          ),
        ],
      ),
    );
  }
}
