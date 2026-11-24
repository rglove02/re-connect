import 'package:flutter/material.dart';

class AppColors {
  static const mint = Color(0xFFD7EBD6);
  static const mintDeep = Color(0xFF8DBF8B);
  static const green = Color(0xFF6CB46A);
  static const dark = Color(0xFF122211);
  static const pink = Color(0xFFF1D0D3);
  static const pinkDeep = Color(0xFFDD98A0);
  static const background = Color(0xFFF0F5F0);
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Figtree',
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green).copyWith(
    primary: AppColors.green,
    onPrimary: AppColors.dark,
    primaryContainer: AppColors.mint,
    onPrimaryContainer: AppColors.dark,
    secondary: AppColors.mintDeep,
    tertiary: AppColors.pinkDeep,
    secondaryContainer: AppColors.mint,
    onSecondaryContainer: AppColors.dark,
    tertiaryContainer: AppColors.pink,
    onTertiaryContainer: AppColors.dark,
    surface: AppColors.background,
    onSurface: AppColors.dark,
    outline: AppColors.dark,
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: Colors.white,
    foregroundColor: AppColors.dark,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.mintDeep, width: 2),
    ),
  ),
);