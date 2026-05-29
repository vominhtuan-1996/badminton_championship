import 'package:flutter/material.dart';

// ─── BRAND PRIMITIVES ────────────────────────────────────────────────────────
class AppPalette {
  // Ink (Stage navy)
  static const Color ink900 = Color(0xFF0B1220);
  static const Color ink800 = Color(0xFF101A2D);
  static const Color ink700 = Color(0xFF1A2540);

  // Cream (Paper)
  static const Color cream50  = Color(0xFFFAFAF7);
  static const Color cream100 = Color(0xFFF3EFE6);
  static const Color cream200 = Color(0xFFE6E0D2);
  static const Color cream300 = Color(0xFFD6CFBD);

  // Lime (Signature — shuttlecock electric)
  static const Color lime500 = Color(0xFFD9FF3A);
  static const Color lime600 = Color(0xFFBCE325);
  static const Color lime700 = Color(0xFF94B71D);

  // Rust (Warm strike accent)
  static const Color rust500 = Color(0xFFFF5A3A);
  static const Color rust600 = Color(0xFFE84A2C);

  // Court green
  static const Color court700 = Color(0xFF11392E);

  // Functional
  static const Color success500 = Color(0xFF2EC27E);
  static const Color warning500 = Color(0xFFF5A524);
  static const Color danger500  = Color(0xFFD70015);
  static const Color info500    = Color(0xFF0071E3);

  // Gray scale (Apple-aligned)
  static const Color gray50  = Color(0xFFFAFAFB);
  static const Color gray100 = Color(0xFFF5F5F7);
  static const Color gray200 = Color(0xFFECECEF);
  static const Color gray300 = Color(0xFFD2D2D7);
  static const Color gray400 = Color(0xFFA1A1A6);
  static const Color gray500 = Color(0xFF86868B);
  static const Color gray600 = Color(0xFF6E6E73);
  static const Color gray700 = Color(0xFF3A3A3C);
  static const Color gray800 = Color(0xFF1D1D1F);
  static const Color gray900 = Color(0xFF0A0A0C);
}

// ─── SEMANTIC COLOR SCHEME ───────────────────────────────────────────────────
class AppColors {
  final Brightness brightness;

  // Surfaces
  final Color background;
  final Color backgroundElevated;
  final Color backgroundSunken;
  final Color backgroundInverse;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textOnAccent;
  final Color textOnInverse;
  final Color textLink;

  // Borders
  final Color borderSubtle;
  final Color borderDefault;
  final Color borderStrong;
  final Color borderFocus;

  // Accent (electric lime)
  final Color accent;
  final Color accentHover;
  final Color accentPress;
  final Color onAccent;

  // Brand stage
  final Color brandStage;
  final Color onBrandStage;

  // Form fields
  final Color fieldBg;
  final Color fieldBgHover;
  final Color fieldBorder;
  final Color fieldBorderFocus;

  // Status
  final Color statusSuccess;
  final Color statusWarning;
  final Color statusDanger;
  final Color statusInfo;

  const AppColors._({
    required this.brightness,
    required this.background,
    required this.backgroundElevated,
    required this.backgroundSunken,
    required this.backgroundInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textOnAccent,
    required this.textOnInverse,
    required this.textLink,
    required this.borderSubtle,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderFocus,
    required this.accent,
    required this.accentHover,
    required this.accentPress,
    required this.onAccent,
    required this.brandStage,
    required this.onBrandStage,
    required this.fieldBg,
    required this.fieldBgHover,
    required this.fieldBorder,
    required this.fieldBorderFocus,
    required this.statusSuccess,
    required this.statusWarning,
    required this.statusDanger,
    required this.statusInfo,
  });

  static const AppColors light = AppColors._(
    brightness: Brightness.light,
    background:           AppPalette.gray100,
    backgroundElevated:   Color(0xFFFFFFFF),
    backgroundSunken:     Color(0xFFEFEFF2),
    backgroundInverse:    AppPalette.ink900,
    textPrimary:          Color(0xFF1D1D1F),
    textSecondary:        Color(0xFF6E6E73),
    textTertiary:         Color(0xFF86868B),
    textDisabled:         Color(0xFFC7C7CC),
    textOnAccent:         AppPalette.ink900,
    textOnInverse:        AppPalette.cream100,
    textLink:             AppPalette.info500,
    borderSubtle:         Color(0x193C3C43),   // rgba(60,60,67,.10)
    borderDefault:        Color(0x2E3C3C43),   // rgba(60,60,67,.18)
    borderStrong:         Color(0x523C3C43),   // rgba(60,60,67,.32)
    borderFocus:          AppPalette.info500,
    accent:               AppPalette.lime500,
    accentHover:          AppPalette.lime600,
    accentPress:          AppPalette.lime700,
    onAccent:             AppPalette.ink900,
    brandStage:           AppPalette.ink900,
    onBrandStage:         AppPalette.cream100,
    fieldBg:              Color(0xFFFFFFFF),
    fieldBgHover:         Color(0xFFFBFBFD),
    fieldBorder:          Color(0x2E3C3C43),
    fieldBorderFocus:     AppPalette.info500,
    statusSuccess:        Color(0xFF1F8A5B),
    statusWarning:        Color(0xFFB86E00),
    statusDanger:         AppPalette.danger500,
    statusInfo:           AppPalette.info500,
  );

  static const AppColors dark = AppColors._(
    brightness: Brightness.dark,
    background:           Color(0xFF000000),
    backgroundElevated:   Color(0xFF1C1C1E),
    backgroundSunken:     Color(0xFF0A0A0C),
    backgroundInverse:    AppPalette.cream100,
    textPrimary:          Color(0xFFF5F5F7),
    textSecondary:        Color(0xFFA1A1A6),
    textTertiary:         Color(0xFF6E6E73),
    textDisabled:         Color(0xFF48484A),
    textOnAccent:         AppPalette.ink900,
    textOnInverse:        Color(0xFF1D1D1F),
    textLink:             Color(0xFF4EA3FF),
    borderSubtle:         Color(0x14FFFFFF),   // rgba(255,255,255,.08)
    borderDefault:        Color(0x2DFFFFFF),   // rgba(255,255,255,.18)
    borderStrong:         Color(0x52FFFFFF),   // rgba(255,255,255,.32)
    borderFocus:          Color(0xFF4EA3FF),
    accent:               AppPalette.lime500,
    accentHover:          Color(0xFFE8FF5C),
    accentPress:          AppPalette.lime600,
    onAccent:             AppPalette.ink900,
    brandStage:           Color(0xFF0A0A0C),
    onBrandStage:         AppPalette.cream100,
    fieldBg:              Color(0xFF1C1C1E),
    fieldBgHover:         Color(0xFF242427),
    fieldBorder:          Color(0x2DFFFFFF),
    fieldBorderFocus:     Color(0xFF4EA3FF),
    statusSuccess:        Color(0xFF30D158),
    statusWarning:        Color(0xFFFFB340),
    statusDanger:         Color(0xFFFF453A),
    statusInfo:           Color(0xFF0A84FF),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
