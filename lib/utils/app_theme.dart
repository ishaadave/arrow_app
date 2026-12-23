import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF78952B);
  static const Color secondaryColor = Color(0xFFB8CC46);
  static const Color backgroundColor = Color(0xFFF8F9F5);
  static const Color textColor = Color(0xFF292929);
  static const Color whiteColor = Colors.white;

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
    ),

    scaffoldBackgroundColor: backgroundColor,

    appBarTheme: const AppBarTheme(
      backgroundColor: whiteColor,
      foregroundColor: textColor,
      elevation: 0,
      centerTitle: true,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF526B19),
        foregroundColor: whiteColor,
        minimumSize: const Size(160, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: whiteColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
    ),
  );
}
