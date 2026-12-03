import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/onboarding/onboarding_storage.dart';
import '../../backend/call_log/call_log_providers.dart';
import 'widgets/onboarding_footer.dart';
import '../nav_bar/nav_bar.dart';
import 'steps/welcome_step.dart';
import 'widgets/onboarding_scaffold.dart';
import 'steps/contact_access.dart';
import 'steps/contact_list_step.dart';

import 'dart:async';

import '../../backend/reminders/reminder_providers.dart';
import 'steps/best_time_step.dart';
import 'steps/notification_access_step.dart';
import 'steps/call_history_step.dart';

// Every screen onboarding can show, in order
enum OnboardingStep {
  welcome,
  contactAccess,
  contactList,
  callHistory,
  tagNow,
  tagPeople,
  frequency,
  bestTime,
  notifications,
}

// First-launch walkthrough
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  OnboardingStep _current = OnboardingStep.welcome;
  bool _tagNow = false;
  bool _contactsAllowed = true;
  bool _hasPeople = true;

  // The steps this user will see based on their choices and the platform
  List<OnboardingStep> get _steps => [
    OnboardingStep.welcome,
    OnboardingStep.contactAccess,
    if (_contactsAllowed) ...[
      OnboardingStep.contactList,
      if (_hasPeople) ...[
        if (ref.read(callLogSourceProvider).isSupported)
          OnboardingStep.callHistory,
        OnboardingStep.tagNow,
        if (_tagNow) OnboardingStep.tagPeople,
        OnboardingStep.frequency,
      ],
    ],
    OnboardingStep.bestTime,
    OnboardingStep.notifications,
  ];

  void _next() {
    final steps = _steps;
    final index = steps.indexOf(_current);
    if (index == steps.length - 1) {
      _finish();
    } else {
      setState(() => _current = steps[index + 1]);
    }
  }

  void _back() {
    final steps = _steps;
    final index = steps.indexOf(_current);
    if (index > 0) setState(() => _current = steps[index - 1]);
  }

  // "Tag now" adds the tagging step, "Do it later" skips it
  void _chooseTagNow(bool tagNow) {
    _tagNow = tagNow;
    _next();
  }

  void _onContactsAnswered(bool allowed) {
    _contactsAllowed = allowed;
    _next();
  }

  void _onContactsChosen(int peopleCount) {
    _hasPeople = peopleCount > 0;
    _next();
  }

  Future<void> _finish() async {
    await ref.read(onboardingStorageProvider).markCompleted();
    unawaited(ref.read(reminderSchedulerProvider).sync());
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => const NavBar()));
  }

  // Placeholders for now
  Widget _buildStep(OnboardingStep step) => switch (step) {
    OnboardingStep.welcome => WelcomeStep(onContinue: _next),
    OnboardingStep.contactAccess => ContactAccessStep(
      onAnswered: _onContactsAnswered,
    ),
    OnboardingStep.contactList => ContactListStep(onDone: _onContactsChosen),
    OnboardingStep.callHistory => CallHistoryStep(onDone: _next),
    OnboardingStep.tagNow => _PlaceholderStep(
      title: 'Sort your people into groups now?',
      buttonLabel: 'Tag now',
      onContinue: () => _chooseTagNow(true),
      secondaryLabel: 'Do it later',
      onSecondary: () => _chooseTagNow(false),
    ),
    OnboardingStep.bestTime => BestTimeStep(onDone: _next),
    OnboardingStep.notifications => NotificationAccessStep(onDone: _next),
    _ => _PlaceholderStep(
      title: step.name,
      buttonLabel: 'Continue',
      onContinue: _next,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    final index = steps.indexOf(_current);

    return PopScope(
      canPop: _current == OnboardingStep.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(_current),
                    child: _buildStep(_current),
                  ),
                ),
              ),
              if (_current != OnboardingStep.welcome)
                OnboardingFooter(
                  step: index,
                  total: steps.length - 1,
                  onBack: _back,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Temporary stand-in until each real screen is built
class _PlaceholderStep extends StatelessWidget {
  const _PlaceholderStep({
    required this.title,
    required this.buttonLabel,
    required this.onContinue,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String buttonLabel;
  final VoidCallback onContinue;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.construction_outlined),
      title: title,
      body: 'Placeholder',
      primaryLabel: buttonLabel,
      onPrimary: onContinue,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
    );
  }
}
