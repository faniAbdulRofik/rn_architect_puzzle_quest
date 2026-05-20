import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const navy = Color(0xFF06101F);
  static const deepNavy = Color(0xFF020814);
  static const blueprint = Color(0xFF0E4D82);
  static const cyan = Color(0xFF51D6FF);
  static const gold = Color(0xFFF4C95D);
  static const metal = Color(0xFF92A4B8);
  static const glass = Color(0x1AFFFFFF);
  static const success = Color(0xFF40E6B8);
  static const danger = Color(0xFFFF6B7A);

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: blueprint,
      brightness: Brightness.dark,
      primary: cyan,
      secondary: gold,
      surface: const Color(0xFF0B1628),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deepNavy,
      colorScheme: colorScheme,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 31,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
          color: Colors.white,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.35,
          color: Color(0xFFE9F1FF),
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          height: 1.35,
          color: Color(0xFFC8D4E6),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: glass,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
