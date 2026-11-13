import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // A widget that displays the header for the home page, including an icon and title.`
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.camera,
              size: 32,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            'RE:Connect',
            style: theme.textTheme.headlineMedium,
          ),
        ],
      ),
    );
  }
}