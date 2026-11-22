import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeHeader extends StatelessWidget implements PreferredSizeWidget {
  const HomeHeader({super.key});

  static const double _height = 72;

  @override 
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppBar(
      toolbarHeight: _height,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      title: Row(
        children: [
          SvgPicture.asset(
            'assets/images/logo.svg',
            height: 44,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 12),
          SvgPicture.asset(
            'assets/images/wordmark.svg',
            height: 19,
            semanticsLabel: 'Re:Connect',
          ),
        ],
      ),
    );
  }
}