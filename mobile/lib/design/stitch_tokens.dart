import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StitchTokens {
  // ── Core palette ──────────────────────────────────────────────────────────
  static const primary = Color(0xFF091426);
  static const onPrimary = Colors.white;
  static const primaryContainer = Color(0xFF1E293B);
  static const onPrimaryContainer = Color(0xFF8590A6);
  static const primaryFixed = Color(0xFFD8E3FB);
  static const onPrimaryFixed = Color(0xFF111C2D);

  static const secondary = Color(0xFF505F76);
  static const onSecondary = Colors.white;
  static const secondaryContainer = Color(0xFFD0E1FB);
  static const onSecondaryContainer = Color(0xFF54647A);

  static const background = Color(0xFFFBF8FA);
  static const surface = Color(0xFFFFFFFF);           // surface-container-lowest
  static const surfaceBright = Color(0xFFFBF8FA);
  static const surfaceContainer = Color(0xFFF0EDEF);
  static const surfaceContainerLow = Color(0xFFF5F3F4);
  static const surfaceContainerHigh = Color(0xFFEAE7E9);
  static const surfaceVariant = Color(0xFFE4E2E3);

  static const textPrimary = Color(0xFF1B1B1D);       // on-surface
  static const textSecondary = Color(0xFF45474C);      // on-surface-variant
  static const outline = Color(0xFF75777D);
  static const outlineVariant = Color(0xFFC5C6CD);

  static const error = Color(0xFFBA1A1A);
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);

  // ── Shape ─────────────────────────────────────────────────────────────────
  /// 4 px — tags, score badges
  static const roundedSm = 4.0;
  /// 8 px — buttons, input fields, TopicInput card
  static const roundedMd = 8.0;
  /// 12 px — main paper cards, modal sheets
  static const roundedLg = 12.0;

  // ── Spacing (4 px base unit) ───────────────────────────────────────────────
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;

  // ── Typography ────────────────────────────────────────────────────────────
  static TextStyle get headlineLarge => GoogleFonts.sourceSerif4(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.28,
        height: 36 / 28,
      );

  static TextStyle get headlineMedium => GoogleFonts.sourceSerif4(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 28 / 20,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        height: 24 / 16,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        height: 20 / 14,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textSecondary,
        letterSpacing: 0.24,
        height: 16 / 12,
      );

  static TextStyle get buttonLabel => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.14,
        height: 20 / 14,
      );

  // ── Theme ─────────────────────────────────────────────────────────────────
  static ThemeData theme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: outline,
      outlineVariant: outlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.sourceSerif4(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        iconTheme: const IconThemeData(color: primary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          side: const BorderSide(color: outlineVariant, width: 1.0),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedMd),
          borderSide: const BorderSide(color: outlineVariant, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedMd),
          borderSide: const BorderSide(color: outlineVariant, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedMd),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: outline,
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: caption,
        labelLarge: buttonLabel,
      ),
      dividerTheme: const DividerThemeData(
        color: outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
