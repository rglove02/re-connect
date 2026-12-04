import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../widgets/onboarding_scaffold.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      showLogo: false,
      centered: true,
      hero: Column(
        children: [
          SvgPicture.asset(
            'assets/images/logo.svg',
            height: 120,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 24),
          SvgPicture.asset(
            'assets/images/wordmark.svg',
            height: 30,
            semanticsLabel: 'Re:Connect',
          ),
        ],
      ),
      title: 'Never lose touch.',
      body: 'Gentle reminders to reach out, so no one slips away.',
      primaryLabel: 'Get Started',
      onPrimary: onContinue,
    );
  }
}
