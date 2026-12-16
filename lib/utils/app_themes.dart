import 'package:flutter/material.dart';

class AppThemes {
  static const Color _seedColor = Color(0xFF1FBDD4);

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    ).copyWith(
      primary: dark ? const Color(0xFF71DDEB) : const Color(0xFF006A85),
      onPrimary: dark ? const Color(0xFF06232C) : Colors.white,
      surface: dark ? const Color(0xFF111C29) : const Color(0xFFF9FBFD),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? const Color(0xFF0A1421) : const Color(0xFFF4F7FA),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? const Color(0xFF0A1421) : const Color(0xFFF4F7FA),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      fontFamily: 'Segoe UI',
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static final ThemeData lightTheme = _theme(Brightness.light);
  static final ThemeData darkTheme = _theme(Brightness.dark);
}
