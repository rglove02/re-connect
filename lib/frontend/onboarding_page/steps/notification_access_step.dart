import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../backend/reminders/reminder_providers.dart';
import '../widgets/onboarding_scaffold.dart';

class NotificationAccessStep extends ConsumerStatefulWidget {
  const NotificationAccessStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<NotificationAccessStep> createState() =>
      _NotificationAccessStepState();
}

class _NotificationAccessStepState
    extends ConsumerState<NotificationAccessStep> {
  bool _asking = false;

  Future<void> _answer(bool turnOn) async {
    setState(() => _asking = true);
    final preferences = ref.read(notificationPreferencesProvider);

    await preferences.savePushEnabled(turnOn);
    await preferences.saveBirthdayEnabled(turnOn);

    if (turnOn) {
      final granted = await ref
          .read(notificationServiceProvider)
          .requestPermissions();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Notifications are off for now. You can turn them on later in your phone's settings.",
            ),
          ),
        );
      }
    }
    if (!mounted) return;
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.notifications_outlined),
      title: 'Let Re:Connect remind you',
      body: "We'll give you a gentle nudge when it's been a while since you talked to someone, and remind you of their birthdays.",
      primaryLabel: _asking ? 'Asking...' : 'Turn on reminders',
      onPrimary: _asking ? null : () => _answer(true),
      secondaryLabel: 'Not now',
      onSecondary: _asking ? null : () => _answer(false),
      child: const _ReminderPreview(),
    );
  }
}

class _ReminderPreview extends StatelessWidget {
  const _ReminderPreview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label:
          "Example reminder: Reminder to call Mom. It's been a while, say hi!",
      excludeSemantics: true,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset('assets/images/logo.svg', height: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Re:Connect',
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                        Text(
                          'now',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reminder to call Mom',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "It's been a while, say hi!",
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
