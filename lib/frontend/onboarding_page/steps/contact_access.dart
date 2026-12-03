import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../backend/contacts_providers.dart';
import '../widgets/onboarding_scaffold.dart';

// Explains why we need contacts, then asks the phone for permission
class ContactAccessStep extends ConsumerStatefulWidget {
  const ContactAccessStep({super.key, required this.onAnswered});

  final ValueChanged<bool> onAnswered;

  @override
  ConsumerState<ContactAccessStep> createState() => _ContactAccessStepState();
}

class _ContactAccessStepState extends ConsumerState<ContactAccessStep> {
  bool _asking = false;

  Future<void> _allow() async {
    setState(() => _asking = true);
    final granted = await ref
        .read(phoneContactsServiceProvider)
        .requestPermission();
    if (!mounted) return;
    setState(() => _asking = false);

    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "No problem. You can add people by hand, or allow contacts later in your phone's settings.",
          ),
        ),
      );
    }
    widget.onAnswered(granted);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.people_outline),
      title: 'Choose who to stay connected with',
      body: 'Re:Connect reads your contacts so you can pick the people you want to keep in touch with.',
      primaryLabel: _asking ? 'Asking...' : 'Allow access',
      onPrimary: _asking ? null : _allow,
      secondaryLabel: 'Not now',
      onSecondary: _asking ? null : () => widget.onAnswered(false),
      child: const _PrivacyPoints(),
    );
  }
}

// What happens with their contacts, in three short points
class _PrivacyPoints extends StatelessWidget {
  const _PrivacyPoints();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card.outlined(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            _Point(
              Icons.checklist_outlined,
              'You choose each person. Nothing is added without you.',
            ),
            _Point(Icons.lock_outline, 'Everything stays on this device.'),
            _Point(Icons.edit_outlined, 'Add or remove people anytime.'),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
