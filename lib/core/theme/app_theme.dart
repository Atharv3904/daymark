import 'package:flutter/material.dart';

/// Centralized Liquid Glass dark theme & design tokens for DayMark,
/// derived from the visual reference screenshots.
class AppTheme {
  AppTheme._();

  static const Color bgObsidian = Color(0xFF070B16);
  static const Color bgDeepNavy = Color(0xFF0D1429);
  static const Color accentBlue = Color(0xFF4C8DFF);
  static const Color accentPurple = Color(0xFF9E5CFF);
  static const Color accentIceBlue = Color(0xFFBBD3FA);

  static const Color glassFill = Color(0x1E3D5AFE);
  static const Color glassInputFill = Color(0x241B274D);
  static const Color glassBorder = Color(0x5293B4FF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3BED6);
  static const Color errorColor = Color(0xFFFF6B7A);
  static const Color warningColor = Color(0xFFFFB84D);
  static const Color successColor = Color(0xFF4CE0A8);

  static const LinearGradient primaryButtonGradient = LinearGradient(
    colors: <Color>[accentBlue, accentPurple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static BoxDecoration glassCardDecoration({double borderRadius = 28}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0x2E4C8DFF), Color(0x1F9E5CFF)],
      ),
      border: Border.all(color: glassBorder, width: 1.2),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: Color(0x334C8DFF),
          blurRadius: 28,
          spreadRadius: -4,
          offset: Offset(0, 12),
        ),
        BoxShadow(
          color: Color(0x55000000),
          blurRadius: 32,
          offset: Offset(0, 16),
        ),
      ],
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgObsidian,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentPurple,
        surface: bgDeepNavy,
        error: errorColor,
        onPrimary: textPrimary,
        onSecondary: textPrimary,
        onSurface: textPrimary,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        bodyMedium: TextStyle(fontSize: 15, color: textSecondary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glassInputFill,
        hintStyle: const TextStyle(color: textSecondary, fontSize: 15),
        errorStyle: const TextStyle(color: errorColor, fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: accentBlue, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: errorColor, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: errorColor, width: 1.4),
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    const Color lightBg = Color(0xFFF4F7FC);
    const Color lightSurface = Color(0xFFFFFFFF);
    const Color lightTextPrimary = Color(0xFF0F172A);
    const Color lightTextSecondary = Color(0xFF475569);
    const Color lightBorder = Color(0xFFD5DFEE);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: accentBlue,
        secondary: accentPurple,
        surface: lightSurface,
        error: errorColor,
        onPrimary: textPrimary,
        onSecondary: textPrimary,
        onSurface: lightTextPrimary,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: lightTextPrimary,
          letterSpacing: -0.5,
        ),
        bodyMedium: TextStyle(fontSize: 15, color: lightTextSecondary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        hintStyle: const TextStyle(color: lightTextSecondary, fontSize: 15),
        errorStyle: const TextStyle(color: errorColor, fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: accentBlue, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: errorColor, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: errorColor, width: 1.4),
        ),
      ),
    );
  }
}
