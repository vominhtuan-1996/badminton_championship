import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_text_style.dart';

class AppTheme {
  static ThemeData light() => _build(AppColors.light);
  static ThemeData dark()  => _build(AppColors.dark);

  static ThemeData _build(AppColors c) {
    final isDark = c.brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness:       c.brightness,
      primary:          c.accent,
      onPrimary:        c.onAccent,
      primaryContainer: c.accentPress,
      onPrimaryContainer: c.onAccent,
      secondary:        AppPalette.rust500,
      onSecondary:      AppPalette.cream100,
      secondaryContainer: AppPalette.rust600,
      onSecondaryContainer: AppPalette.cream100,
      tertiary:         AppPalette.court700,
      onTertiary:       AppPalette.cream100,
      error:            c.statusDanger,
      onError:          Colors.white,
      surface:          c.backgroundElevated,
      onSurface:        c.textPrimary,
      surfaceContainerHighest: c.backgroundSunken,
      onSurfaceVariant: c.textSecondary,
      outline:          c.borderDefault,
      outlineVariant:   c.borderSubtle,
      shadow:           isDark ? Colors.black : const Color(0xFF0B1220),
      inverseSurface:   c.backgroundInverse,
      onInverseSurface: c.textOnInverse,
      scrim:            isDark ? Colors.black54 : Colors.black38,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      textTheme: AppTextStyles.textTheme,

      // ── AppBar ──────────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: c.backgroundElevated,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyles.h4.copyWith(color: c.textPrimary),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),

      // ── Card ────────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: c.backgroundElevated,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brX2l),
        margin: EdgeInsets.zero,
      ),

      // ── Elevated Button ─────────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
          elevation: 0,
          textStyle: AppTextStyles.label.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.01 * 13,
          ),
        ),
      ),

      // ── Outlined Button ─────────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
          side: BorderSide(color: c.borderDefault),
          textStyle: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // ── Text Button ─────────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.textLink,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
          textStyle: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // ── Input / TextField ────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.fieldBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        constraints: const BoxConstraints(minHeight: 54),
        border: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: BorderSide(color: c.fieldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: BorderSide(color: c.fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: BorderSide(color: c.fieldBorderFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: BorderSide(color: c.statusDanger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: BorderSide(color: c.statusDanger, width: 1.5),
        ),
        hintStyle: AppTextStyles.body.copyWith(color: c.textTertiary),
        labelStyle: AppTextStyles.body.copyWith(color: c.textSecondary),
        errorStyle: AppTextStyles.caption.copyWith(color: c.statusDanger),
      ),

      // ── Chip ────────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: c.backgroundSunken,
        labelStyle: AppTextStyles.mono.copyWith(color: c.textSecondary),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),

      // ── Divider ─────────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: c.borderSubtle,
        thickness: 1,
        space: 1,
      ),

      // ── Bottom Sheet ────────────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.backgroundElevated,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.x3l)),
        ),
        elevation: 0,
        modalElevation: 0,
      ),

      // ── Dialog ──────────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: c.backgroundElevated,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brX2l),
        elevation: 0,
        titleTextStyle: AppTextStyles.h3.copyWith(color: c.textPrimary),
        contentTextStyle: AppTextStyles.body.copyWith(color: c.textSecondary),
      ),

      // ── Snack Bar ───────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.brandStage,
        contentTextStyle: AppTextStyles.body.copyWith(color: c.onBrandStage),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        behavior: SnackBarBehavior.floating,
      ),

      // ── List Tile ───────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        titleTextStyle: AppTextStyles.body.copyWith(color: c.textPrimary),
        subtitleTextStyle: AppTextStyles.bodySmall.copyWith(color: c.textSecondary),
      ),

      // ── Switch ──────────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.onAccent;
          return c.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.accent;
          return c.borderDefault;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Navigation Bar ──────────────────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.backgroundElevated,
        indicatorColor: c.accent.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: c.accent, size: 24);
          }
          return IconThemeData(color: c.textTertiary, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTextStyles.caption.copyWith(
              color: c.accent,
              fontWeight: FontWeight.w600,
            );
          }
          return AppTextStyles.caption.copyWith(color: c.textTertiary);
        }),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
