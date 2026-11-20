
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'frontend/nav_bar/nav_bar.dart';
import 'frontend/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

// The main application widget that sets up the MaterialApp and provides the navigation bar as the home page.oject
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const NavBar(),
    );
  }
}
