import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryYellow = Color(0xFFFFD700);
  static const Color secondaryBlack = Color(0xFF121212);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryYellow,
        primary: primaryYellow,
        onPrimary: Colors.black,
        surface: Colors.white,
        // Eliminamos 'background' que está obsoleto y usamos 'surface'
      ),
      textTheme: GoogleFonts.lexendDecaTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryYellow,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
    );
  }
}
