import 'package:flutter/material.dart';

import '../widgets/onboarding_points.dart';
import '../widgets/onboarding_scaffold.dart';

class MapIntroStep extends StatelessWidget {
  const MapIntroStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      hero: const OnboardingIcon(Icons.bubble_chart_outlined),
      title: 'How your map works',
      body: 'Everyone you keep in touch with floats on your home screen.',
      primaryLabel: 'Go to my map',
      onPrimary: onDone,
      child: const OnboardingPoints([
        (Icons.adjust, 'Closer to the middle means you talk more often.'),
        (
          Icons.notifications_active_outlined,
          'A red dot means it\'s time to reach out.',
        ),
        (Icons.palette_outlined, 'The outline colour shows their tag.'),
        (Icons.touch_app_outlined, 'Tap someone to see their details.'),
      ]),
    );
  }
}
