import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ============================================================================
/// PANENARA DESIGN SYSTEM (SINGLE SOURCE OF TRUTH)
/// ============================================================================
/// Seluruh token warna, tipografi (Plus Jakarta Sans), spacing (kelipatan 8),
/// radius kartu (20), dan bayangan lembut terpusat di sini.
/// ============================================================================
class PanenaraTheme {
  // ── Brand & Semantic Colors ────────────────────────────────────────────────
  static const Color darkGreenBg = Color(0xFF123D2A);
  static const Color primaryGreen = Color(0xFF1F8A4C);
  static const Color freshGreen = Color(0xFF4CC27A);
  static const Color lightMint = Color(0xFFE6F4EA);
  static const Color scaffoldBg = Color(0xFFF6F9F5);
  static const Color goldAccent = Color(0xFFF2A93B);
  static const Color dangerRed = Color(0xFFE5484D);

  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF2F7F3);
  static const Color badgeGreenBg = Color(0xFFE6F4EA);
  static const Color borderSubtle = Color(0xFFDCE7DF);

  // ── Accessible Text Colors (WCAG AA) ───────────────────────────────────────
  static const Color textWhite = Color(0xFFFDFFFE);
  static const Color textSubtle = Color(0xFFD9E8DE);
  static const Color textDark = Color(0xFF123D2A);
  static const Color textMuted = Color(0xFF4D6357);
  static const Color textHint = Color(0xFF5D7267);
  static const Color inputBg = Colors.white;

  // ── Spacing & Radius Tokens (Kelipatan 8) ──────────────────────────────────
  static const double space8 = 8.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  static const double cardRadius = 20.0;
  static const double buttonRadius = 14.0;
  static const double chipRadius = 20.0;
  static const double inputRadius = 14.0;

  // ── Gradients ──────────────────────────────────────────────────────────────
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkGreenBg, Color(0xFF174F36)],
  );

  static const LinearGradient primaryCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, Color(0xFF156336)],
  );

  static const LinearGradient authGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      darkGreenBg,
      Color(0xFF185137),
      primaryGreen,
      darkGreenBg,
    ],
  );

  // ── Soft Elevations ────────────────────────────────────────────────────────
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0D123D2A),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> heroShadow = [
    BoxShadow(
      color: Color(0x24123D2A),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> inputShadow = [
    BoxShadow(
      color: Color(0x0F123D2A),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: Color(0x261F8A4C),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  // ── Typography Hierarchy (Plus Jakarta Sans) ───────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.plusJakartaSans(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: textDark,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle get headlineMedium => GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textDark,
        letterSpacing: -0.3,
        height: 1.25,
      );

  static TextStyle get titleMedium => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textDark,
        letterSpacing: -0.2,
        height: 1.3,
      );

  static TextStyle get titleSmall => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: textDark,
        height: 1.35,
      );

  static TextStyle get bodyMedium => GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: textDark,
        height: 1.45,
      );

  static TextStyle get bodyMuted => GoogleFonts.plusJakartaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: textMuted,
        height: 1.4,
      );

  static TextStyle get labelSmall => GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: textMuted,
        height: 1.3,
      );

  // Backward-compatible auth text styles (Plus Jakarta Sans)
  static TextStyle get titleLarge => GoogleFonts.plusJakartaSans(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: textWhite,
        letterSpacing: -0.3,
      );

  static TextStyle get subtitle => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textSubtle,
        height: 1.45,
      );

  static TextStyle get fieldLabel => GoogleFonts.plusJakartaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  static TextStyle get inputText => GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: textDark,
      );

  static TextStyle get inputHint => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textHint,
      );

  static TextStyle get buttonText => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.1,
      );

  static TextStyle get linkText => GoogleFonts.plusJakartaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      );

  static TextStyle get bodySmall => GoogleFonts.plusJakartaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      );

  // ── MaterialApp ThemeData ──────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: baseText,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        primary: primaryGreen,
        secondary: freshGreen,
        surface: surfaceWhite,
        error: dangerRed,
        brightness: Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkGreenBg,
        foregroundColor: textWhite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: headlineMedium.copyWith(color: textWhite),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkGreenBg,
        contentTextStyle: bodySmall.copyWith(color: textWhite),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
