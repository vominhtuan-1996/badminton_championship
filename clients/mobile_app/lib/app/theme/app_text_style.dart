import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:badmintion_championship/app/theme/app_colors.dart';
import 'package:badmintion_championship/core/global/var_global.dart';

// ─── FONT SIZE SCALE (matches CSS tokens) ────────────────────────────────────
class AppFontSize {
  static const double xs   = 11;
  static const double sm   = 13;
  static const double base = 15;
  static const double md   = 17;
  static const double lg   = 20;
  static const double xl   = 24;
  static const double x2l  = 32;
  static const double x3l  = 44;
  static const double x4l  = 64;
  static const double x5l  = 96;
  static const double x6l  = 140;
}

class AppTextStyles {
  // ─── DISPLAY — Bebas Neue (hero numerals, big titles) ──────────────────────
  static TextStyle get display1 => _bebas(AppPalette.gray800, AppFontSize.x6l, letterSpacing: -0.012);
  static TextStyle get display2 => _bebas(AppPalette.gray800, AppFontSize.x5l, letterSpacing: -0.012);
  static TextStyle get display3 => _bebas(AppPalette.gray800, AppFontSize.x4l, letterSpacing: -0.012);

  // ─── HEADINGS — Inter semibold ──────────────────────────────────────────────
  static TextStyle get h1 => _inter(AppPalette.gray800, AppFontSize.x3l, FontWeight.w600, letterSpacing: -0.02);
  static TextStyle get h2 => _inter(AppPalette.gray800, AppFontSize.x2l, FontWeight.w600, letterSpacing: -0.02);
  static TextStyle get h3 => _inter(AppPalette.gray800, AppFontSize.xl,  FontWeight.w600);
  static TextStyle get h4 => _inter(AppPalette.gray800, AppFontSize.lg,  FontWeight.w600);

  // ─── BODY — Inter ───────────────────────────────────────────────────────────
  static TextStyle get bodyLarge  => _inter(AppPalette.gray800, AppFontSize.md,   FontWeight.w400, height: 1.65);
  static TextStyle get body       => _inter(AppPalette.gray800, AppFontSize.base, FontWeight.w400, height: 1.45);
  static TextStyle get bodySmall  => _inter(AppPalette.gray800, AppFontSize.sm,   FontWeight.w400, height: 1.45);

  // ─── LABEL / UI ─────────────────────────────────────────────────────────────
  static TextStyle get label      => _inter(AppPalette.gray800, AppFontSize.sm,  FontWeight.w500);
  static TextStyle get caption    => _inter(AppPalette.gray500, AppFontSize.xs,  FontWeight.w400);

  // ─── MONO — JetBrains Mono (labels, codes, technical) ───────────────────────
  static TextStyle get mono    => _mono(AppPalette.gray800, AppFontSize.xs, letterSpacing: 0.14);
  static TextStyle get eyebrow => _mono(AppPalette.gray500, AppFontSize.xs, letterSpacing: 0.18);

  // ─── ITALIC FLOURISH — Fraunces ─────────────────────────────────────────────
  static TextStyle get italic => TextStyle(
    fontFamily: GoogleFonts.fraunces().fontFamily,
    fontSize: AppFontSize.lg * textScale,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.italic,
    color: AppPalette.gray800,
  );

  // ─── THEME TEXT THEME (for ThemeData) ───────────────────────────────────────
  static TextTheme get textTheme => TextTheme(
    displayLarge:  _inter(AppPalette.gray800, 57, FontWeight.w400),
    displayMedium: _inter(AppPalette.gray800, 45, FontWeight.w400),
    displaySmall:  _inter(AppPalette.gray800, 36, FontWeight.w400),
    headlineLarge:  h1,
    headlineMedium: h2,
    headlineSmall:  h3,
    titleLarge:    _inter(AppPalette.gray800, AppFontSize.xl,   FontWeight.w600),
    titleMedium:   _inter(AppPalette.gray800, AppFontSize.base, FontWeight.w500),
    titleSmall:    _inter(AppPalette.gray800, AppFontSize.sm,   FontWeight.w500),
    bodyLarge:     bodyLarge,
    bodyMedium:    body,
    bodySmall:     bodySmall,
    labelLarge:    label,
    labelMedium:   caption,
    labelSmall:    _mono(AppPalette.gray500, AppFontSize.xs),
  );

  // ─── PRIVATE HELPERS ────────────────────────────────────────────────────────
  static TextStyle _inter(Color color, double size, FontWeight weight,
      {double? height, double? letterSpacing}) {
    return TextStyle(
      fontFamily: GoogleFonts.inter().fontFamily,
      color: color,
      fontSize: size * textScale,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing != null ? letterSpacing * size : null,
    );
  }

  static TextStyle _bebas(Color color, double size, {double? letterSpacing}) {
    return TextStyle(
      fontFamily: GoogleFonts.bebasNeue().fontFamily,
      color: color,
      fontSize: size * textScale,
      fontWeight: FontWeight.w400,
      letterSpacing: letterSpacing != null ? letterSpacing * size : null,
      height: 0.92,
    );
  }

  static TextStyle _mono(Color color, double size, {double? letterSpacing}) {
    return TextStyle(
      fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
      color: color,
      fontSize: size * textScale,
      fontWeight: FontWeight.w400,
      letterSpacing: letterSpacing != null ? letterSpacing * size : null,
    );
  }

  // ─── LEGACY COMPAT (giữ để không break code cũ) ─────────────────────────────
  static TextStyle get themeBodyMedium => body;
  static TextStyle get themeBodyLarge  => bodyLarge;
  static TextStyle get themeBodySmall  => bodySmall;
  static TextStyle get themeTitleLarge  => AppTextStyles.h3;
  static TextStyle get themeTitleMedium => AppTextStyles.label;
  static TextStyle get themeLabelLarge  => AppTextStyles.label;

  static TextStyle textStyleManrope(Color color, double fontSize,
      [FontWeight fontWe = FontWeight.w500,
      FontStyle fontStyle = FontStyle.normal]) {
    return TextStyle(
      fontFamily: GoogleFonts.inter().fontFamily,
      color: color,
      fontSize: fontSize * textScale,
      fontWeight: fontWe,
      fontStyle: fontStyle,
    );
  }

  static TextStyle textStyleInter(Color color, double fontSize,
      [FontWeight fontWe = FontWeight.w500,
      FontStyle fontStyle = FontStyle.normal]) {
    return _inter(color, fontSize, fontWe);
  }
}
