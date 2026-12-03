import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    this.hero,
    required this.title,
    this.body,
    this.child,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.centered = false,
    this.showLogo = true,
  });

  final Widget? hero;
  final String title;
  final String? body;
  final Widget? child;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool centered;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              crossAxisAlignment: centered
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
              children: [
                if (showLogo)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SvgPicture.asset(
                      'assets/images/logo.svg',
                      height: 36,
                      excludeFromSemantics: true,
                    ),
                  ),
                const Spacer(),
                if (hero != null) ...[
                  Center(child: hero!),
                  const SizedBox(height: 32),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: textAlign,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (body != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    body!,
                    textAlign: textAlign,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (child != null) ...[
                  const SizedBox(height: 24),
                  child!,
                ],
                const Spacer(),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: onPrimary,
                  child: Text(primaryLabel),
                ),
                if (secondaryLabel != null) ...[
                  const SizedBox(height: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: colors.onSurface,
                        backgroundColor: colors.surfaceContainerLowest,
                        side: BorderSide(color: colors.secondary, width: 1.5),
                      ),
                      onPressed: onSecondary,
                      child: Text(secondaryLabel!),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class OnboardingIcon extends StatelessWidget {
  const OnboardingIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 44, color: colors.onSecondaryContainer),
      ),
    );
  }
}