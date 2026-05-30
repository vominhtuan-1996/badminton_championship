import 'package:flutter/material.dart';

// Design tokens — shadows (light & dark variants)
class AppShadows {
  // ── Light mode shadows ───────────────────────────────────────────────────────
  static const List<BoxShadow> smLight = [
    BoxShadow(color: Color(0x0F0B1220), blurRadius: 2,  offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A0B1220), blurRadius: 1,  offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> mdLight = [
    BoxShadow(color: Color(0x140B1220), blurRadius: 12, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x0A0B1220), blurRadius: 4,  offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> lgLight = [
    BoxShadow(color: Color(0x1E0B1220), blurRadius: 32, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0F0B1220), blurRadius: 8,  offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> xlLight = [
    BoxShadow(color: Color(0x2E0B1220), blurRadius: 64, offset: Offset(0, 24)),
    BoxShadow(color: Color(0x140B1220), blurRadius: 16, offset: Offset(0, 8)),
  ];

  // Focus rings
  static const List<BoxShadow> focusLight = [
    BoxShadow(color: Color(0x260071E3), blurRadius: 0, spreadRadius: 4),
  ];
  static const List<BoxShadow> accentLight = [
    BoxShadow(color: Color(0x40D9FF3A), blurRadius: 0, spreadRadius: 4),
  ];

  // ── Dark mode shadows ────────────────────────────────────────────────────────
  static const List<BoxShadow> smDark = [
    BoxShadow(color: Color(0x59000000), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> mdDark = [
    BoxShadow(color: Color(0x80000000), blurRadius: 12, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x4D000000), blurRadius: 4,  offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> lgDark = [
    BoxShadow(color: Color(0x99000000), blurRadius: 32, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x59000000), blurRadius: 8,  offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> xlDark = [
    BoxShadow(color: Color(0xB3000000), blurRadius: 64, offset: Offset(0, 24)),
    BoxShadow(color: Color(0x66000000), blurRadius: 16, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> focusDark = [
    BoxShadow(color: Color(0x404EA3FF), blurRadius: 0, spreadRadius: 4),
  ];
  static const List<BoxShadow> accentDark = [
    BoxShadow(color: Color(0x4DD9FF3A), blurRadius: 0, spreadRadius: 4),
  ];

  // ── Context-aware helpers ────────────────────────────────────────────────────
  static List<BoxShadow> sm(BuildContext context)     => _isDark(context) ? smDark     : smLight;
  static List<BoxShadow> md(BuildContext context)     => _isDark(context) ? mdDark     : mdLight;
  static List<BoxShadow> lg(BuildContext context)     => _isDark(context) ? lgDark     : lgLight;
  static List<BoxShadow> xl(BuildContext context)     => _isDark(context) ? xlDark     : xlLight;
  static List<BoxShadow> focus(BuildContext context)  => _isDark(context) ? focusDark  : focusLight;
  static List<BoxShadow> accent(BuildContext context) => _isDark(context) ? accentDark : accentLight;

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}
