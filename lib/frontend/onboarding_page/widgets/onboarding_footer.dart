import 'package:flutter/material.dart';

// Back arrow and progress circle at the bottom of each onboarding step
class OnboardingFooter extends StatelessWidget {
  const OnboardingFooter({
    super.key,
    required this.step,
    required this.total,
    required this.onBack,
  });

  final int step;
  final int total;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 24, 16),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: Icon(Icons.adaptive.arrow_back),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: step / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              color: colors.secondary,
              backgroundColor: colors.secondaryContainer,
            ),
          ),
          const SizedBox(width: 16),
          Text('$step of $total', style: theme.textTheme.labelLarge),
        ],
      ),
    );
  }
}
