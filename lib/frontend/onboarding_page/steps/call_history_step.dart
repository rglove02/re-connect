import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../backend/call_log/call_log_background.dart';
import '../../../backend/call_log/call_log_providers.dart';
import '../widgets/onboarding_points.dart';
import '../widgets/onboarding_scaffold.dart';

// Android only: offers to log calls automatically
class CallHistoryStep extends ConsumerStatefulWidget {
  const CallHistoryStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<CallHistoryStep> createState() => _CallHistoryStepState();
}

class _CallHistoryStepState extends ConsumerState<CallHistoryStep> {
  bool _asking = false;

  Future<void> _allow() async {
    setState(() => _asking = true);
    final enabled = await ref.read(callLogSyncServiceProvider).enable();
    if (enabled) await CallLogBackground.schedule();
    if (!mounted) return;

    if (!enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No problem. You can turn this on later in Settings.'),
        ),
      );
    }
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.phone_in_talk_outlined),
      title: 'Log your calls automatically',
      body: "Re:Connect can notice when you call someone on your list, so you don't have to log it yourself.",
      primaryLabel: _asking ? 'Asking...' : 'Allow access',
      onPrimary: _asking ? null : _allow,
      secondaryLabel: 'Not now',
      onSecondary: _asking ? null : widget.onDone,
      child: const OnboardingPoints([
        (Icons.update, 'Starts from now. Past calls are not imported.'),
        (
          Icons.lock_outline,
          'Only who you called and when is saved, never the number or call details.',
        ),
        (Icons.toggle_on_outlined, 'Turn it off anytime in Settings.'),
      ]),
    );
  }
}
