import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/onboarding/onboarding_storage.dart';
import '../nav_bar/nav_bar.dart';

// First launch walkthrough
class OnboardingFlow extends ConsumerWidget {
  const OnboardingFlow({super.key});

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    await ref.read(onboardingStorageProvider).markCompleted();
    if(!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const NavBar()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: FilledButton(
            onPressed: () => _finish(context, ref),
            child: const Text('Get Started'),
          ),
        ),
      ),
    );
  }
}