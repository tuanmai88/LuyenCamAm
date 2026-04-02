import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color palette
  static const Color bgDark = Color(0xFF0F0F1A);
  static const Color bgCard = Color(0xFF1A1A2E);
  static const Color bgSurface = Color(0xFF252540);
  static const Color gold = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFE8C97A);
  static const Color goldDim = Color(0xFF8B6914);
  static const Color textMain = Color(0xFFF0EAD6);
  static const Color textMuted = Color(0xFF8A8AAA);
  static const Color pianoWhite = Color(0xFFFAF7F0);
  static const Color pianoBlack = Color(0xFF1C1C28);
  static const Color correctGreen = Color(0xFF2ECC71);
  static const Color wrongRed = Color(0xFFE74C3C);
  static const Color staffLine = Color(0xFF4A4A6A);
  static const Color noteHead = Color(0xFFE8C97A);
  static const Color accent = Color(0xFF7B68EE);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: goldLight,
        surface: bgCard,
        onPrimary: bgDark,
        onSecondary: bgDark,
        onSurface: textMain,
      ),
      textTheme: GoogleFonts.latoTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            color: textMain,
            fontSize: 32,
            fontWeight: FontWeight.w300,
            letterSpacing: 2,
          ),
          displayMedium: TextStyle(
            color: textMain,
            fontSize: 24,
            fontWeight: FontWeight.w300,
            letterSpacing: 1.5,
          ),
          titleLarge: TextStyle(
            color: gold,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
          ),
          titleMedium: TextStyle(
            color: textMain,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
          ),
          bodyLarge: TextStyle(
            color: textMain,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
          bodyMedium: TextStyle(
            color: textMuted,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
          labelSmall: TextStyle(
            color: textMuted,
            fontSize: 10,
            letterSpacing: 2,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: bgDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      cardTheme: CardTheme(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x40C9A84C), width: 1),
        ),
      ),
    );
  }

  // Gradient decorations
  static const BoxDecoration goldGradientDecoration = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [gold, goldDim],
    ),
    borderRadius: BorderRadius.all(Radius.circular(24)),
  );

  static BoxDecoration cardDecoration({double opacity = 1.0}) => BoxDecoration(
    color: bgCard.withOpacity(opacity),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: gold.withOpacity(0.25),
      width: 1,
    ),
  );

  static BoxDecoration surfaceDecoration = BoxDecoration(
    color: bgSurface,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: gold.withOpacity(0.15),
      width: 0.5,
    ),
  );
}
