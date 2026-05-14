import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Visual identity. Refined dark with a single cyan accent —
/// deliberately understated. The color palette intentionally matches the
/// author's portfolio so brand recognition carries between projects.
class AppColors {
  AppColors._();

  static const bg = Color(0xFF0A0A0B);
  static const surface = Color(0xFF111114);
  static const surfaceHi = Color(0xFF18181C);
  static const border = Color(0xFF1F1F25);
  static const borderHi = Color(0xFF2A2A33);

  static const text = Color(0xFFFAFAFA);
  static const textSecondary = Color(0xFFA1A1AA);
  static const textTertiary = Color(0xFF71717A);

  static const accent = Color(0xFF22D3EE);
  static const accentDim = Color(0xFF06B6D4);
  static const accentGlow = Color(0x2922D3EE);

  static const success = Color(0xFF4ADE80);
  static const error = Color(0xFFFF6B6B);
  static const warning = Color(0xFFFBBF24);

  static const userBubble = Color(0xFF1A1F26);
  static const userBubbleBorder = Color(0xFF22D3EE);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    // We compose Google Fonts text styles at build time so they fall back
    // gracefully if the font fetch fails.
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        onPrimary: AppColors.bg,
        onSurface: AppColors.text,
        error: AppColors.error,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.textTertiary,
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.bg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
      iconTheme: const IconThemeData(color: AppColors.textSecondary),
    );
  }

  /// JetBrains Mono — used for code blocks and "developer" labels.
  static TextStyle get mono => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        color: AppColors.textSecondary,
      );
}
