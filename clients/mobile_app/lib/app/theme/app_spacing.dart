// Design tokens — 4px base grid
// RULE: Mọi spacing/padding PHẢI dùng class này. Không hardcode số trực tiếp.
// Nếu giá trị chưa có → bổ sung vào đây trước khi dùng.
class AppSpacing {
  // ── Core scale ────────────────────────────────────────────────────────────
  static const double s0  = 0;
  static const double s1  = 4;
  static const double s2  = 8;
  static const double s3  = 12;
  static const double s4  = 16;
  static const double s5  = 20;
  static const double s6  = 24;
  static const double s7  = 28;   // Form gap, between-section small
  static const double s8  = 32;
  static const double s9  = 36;   // Hero sub-spacing, gutter-lg
  static const double s10 = 40;
  static const double s11 = 44;   // Min touch target (Apple HIG)
  static const double s12 = 48;
  static const double s14 = 56;   // Tab bar height
  static const double s16 = 64;
  static const double s20 = 80;
  static const double s24 = 96;
  static const double s32 = 128;

  // ── Layout ────────────────────────────────────────────────────────────────
  static const double gutter   = 24;   // Horizontal page gutter
  static const double gutterLg = 36;   // Large screen gutter

  // ── Semantic aliases ──────────────────────────────────────────────────────
  static const double iconGap       = s2;   // Gap giữa icon và label
  static const double chipPadding   = s3;   // Padding ngang trong chip/badge
  static const double cardPadding   = s4;   // Padding trong card
  static const double buttonPadding = s5;   // Padding ngang button
  static const double sectionGap    = s8;   // Khoảng cách giữa sections
  static const double pagePadding   = s12;  // Padding top/bottom của page
  static const double touchTarget   = s11;  // Minimum touch target size
}
