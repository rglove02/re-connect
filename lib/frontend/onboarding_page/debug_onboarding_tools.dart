import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/onboarding/onboarding_storage.dart';
import 'onboarding_flow.dart';

// TEMP
class DebugOnboardingTools extends ConsumerWidget {
  const DebugOnboardingTools({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDebugMode) return const SizedBox.shrink();

    return ListTile(
      leading: const Icon(Icons.restart_alt),
      title: const Text('Replay onboarding'),
      subtitle: const Text('Debug only'),
      onTap: () async {
        await ref.read(onboardingStorageProvider).reset();
        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const OnboardingFlow()),
          (_) => false,
        );
      },
    );
  }
}
