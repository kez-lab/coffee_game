import 'package:flutter/material.dart';

class AppTheme {
  // Color palette
  static const Color coffeeBrown = Color(0xFF6F4E37);
  static const Color warmGrey = Color(0xFFEBE5CE);
  static const Color lightBrown = Color(0xFFA69080);
  static const Color darkBrown = Color(0xFF4E342E);
  static const Color beanBrown = Color(0xFF8D6E63);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: coffeeBrown,
        surface: warmGrey, // Use surface instead of deprecated background
        primary: coffeeBrown,
        secondary: lightBrown,
      ),
      scaffoldBackgroundColor: warmGrey,
      appBarTheme: const AppBarTheme(
        backgroundColor: coffeeBrown,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
