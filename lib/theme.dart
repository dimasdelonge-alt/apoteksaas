import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF1565C0);     // Strong brand blue
  static const Color secondary = Color(0xFF1E88E5);   // Lighter brand blue
  static const Color accent = Color(0xFF009688);      // Teal green (login button)
  static const Color accentDark = Color(0xFF00796B);  // Darker teal green
  
  // Neutral Colors
  static const Color background = Color(0xFFF4F6F9);  // Page background
  static const Color surface = Color(0xFFFFFFFF);     // Cards & containers
  static const Color textPrimary = Color(0xFF263238); // Dark text
  static const Color textSecondary = Color(0xFF546E7A); // Muted text
  
  // Sidebar Colors (Dark theme style)
  static const Color sidebarBackground = Color(0xFF0D1E3D); // Deep dark blue
  static const Color sidebarSelected = Color(0xFF1A305C);   // Selected item background
  static const Color sidebarHover = Color(0xFF15264A);      // Hover/Highlight
  static const Color sidebarText = Color(0xFFB0BEC5);       // Sidebar unselected text
  static const Color sidebarTextSelected = Color(0xFFFFFFFF); // Sidebar selected text
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'sans-serif', // Falls back to system default
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCFD8DC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCFD8DC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
