import 'package:flutter/material.dart';

// A while card with short icon + text points, used to explain a permission
class OnboardingPoints extends StatelessWidget{
  const OnboardingPoints(this.points, {super.key});

  final List<(IconData, String)> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card.outlined(
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              for (final (icon, text) in points)
                ListTile(
                  dense: true,
                  leading: Icon(icon),
                  title: Text(text, style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
          ),
        );
      }
    }