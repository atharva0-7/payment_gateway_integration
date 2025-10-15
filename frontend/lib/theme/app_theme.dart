import 'package:flutter/material.dart';

class AppTheme {
  static const Color _primaryColor = Color(0xFF0F62FE);
  static const Color _primaryPressedColor = Color(0xFF0043CE);
  static const Color _primaryDisabledColor = Color(0xFFB3B9C4);
  static const Color _successColor = Color(0xFF198055);
  static const Color _errorColor = Color(0xFFE34935);
  static const Color _warningColor = Color(0xFF8E6A00);
  static const Color _textPrimary = Color(0xFF172B4D);
  static const Color _textSecondary = Color(0xFF44546F);
  static const Color _textTertiary = Color(0xFF626F86);
  static const Color _surfaceL1 = Color(0xFFF5F7FA);
  static const Color _surfaceL2 = Color(0xFFFFFFFF);
  static const Color _borderColor = Color.fromARGB(255, 1, 4, 9);
  static const Color _separatorColor = Color(0xFFDCDFE4);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: _primaryColor,
        primaryContainer: _primaryColor.withValues(alpha: 0.1),
        secondary: _successColor,
        error: _errorColor,
        surface: _surfaceL2,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onError: Colors.white,
        onSurface: _textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _primaryColor,
          side: const BorderSide(color: _primaryColor),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: _surfaceL2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: _textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: _textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          color: _textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: _textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: _textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: _textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: _textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: _textSecondary, fontSize: 14),
        bodySmall: TextStyle(color: _textTertiary, fontSize: 12),
      ),
      dividerTheme: const DividerThemeData(
        color: _separatorColor,
        thickness: 1,
      ),
      scaffoldBackgroundColor: _surfaceL1,
    );
  }

  // Helper methods for custom colors
  static Color get primaryColor => _primaryColor;
  static Color get primaryPressedColor => _primaryPressedColor;
  static Color get primaryDisabledColor => _primaryDisabledColor;
  static Color get successColor => _successColor;
  static Color get errorColor => _errorColor;
  static Color get warningColor => _warningColor;
  static Color get textPrimary => _textPrimary;
  static Color get textSecondary => _textSecondary;
  static Color get textTertiary => _textTertiary;
  static Color get surfaceL1 => _surfaceL1;
  static Color get surfaceL2 => _surfaceL2;
  static Color get borderColor => _borderColor;
  static Color get separatorColor => _separatorColor;
}
