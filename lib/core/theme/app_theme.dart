import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // TEMA CLARO

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.lightBackground,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,

        brightness: Brightness.light,
      ),

      appBarTheme: const AppBarTheme(
        elevation: 0,

        centerTitle: true,

        backgroundColor: AppColors.lightSurface,

        foregroundColor: AppColors.lightTextPrimary,
      ),

      cardTheme: CardThemeData(
        color: AppColors.lightSurface,

        elevation: 0,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,

        fillColor: AppColors.lightSurface,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,

        indicatorColor: Color(0xFFE8EAF6),
      ),

      dividerColor: AppColors.lightBorder,
    );
  }

  // TEMA OSCURO
  
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,

      brightness: Brightness.dark,

      scaffoldBackgroundColor: AppColors.darkBackground,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,

        brightness: Brightness.dark,
      ),

      appBarTheme: const AppBarTheme(
        elevation: 0,

        centerTitle: true,

        backgroundColor: AppColors.darkBackground,

        foregroundColor: Colors.white,
      ),

      cardTheme: CardThemeData(
        color: AppColors.darkSurface,

        elevation: 0,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,

        fillColor: AppColors.darkSurface,

        labelStyle: const TextStyle(color: Colors.white70),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,

        indicatorColor: Color(0xFF39206F),
      ),

      dividerColor: AppColors.darkBorder,
    );
  }
}
