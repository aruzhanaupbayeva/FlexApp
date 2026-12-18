import 'package:flutter/material.dart';

/// Brand colors of FlexApp.
class AppColors {
  AppColors._();

  static const purple = Color(0xFF7B61FF);
  static const purpleDark = Color(0xFF4934A5);
  static const darkBackground = Color(0xFF111118);
  static const darkCard = Color(0xFF20202C);
  static const tagDark = Color(0xFF34295D);
  static const tagTextDark = Color(0xFFCEC4FF);

  static const lightBackground = Color(0xFFF6F5FB);
  static const tagLight = Color(0xFFE6E0FF);

  static const brandGradient = LinearGradient(
    colors: [purple, purpleDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Light and dark themes. The selected one is saved on disk by ThemeProvider.
class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.purple,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.purple,
          surface: AppColors.darkBackground,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBackground,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardThemeData(color: AppColors.darkCard),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.purple,
        ).copyWith(primary: AppColors.purple),
        scaffoldBackgroundColor: AppColors.lightBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.lightBackground,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardThemeData(color: Colors.white),
      );
}
