import 'package:flutter/material.dart';

// Design tokens — motion/animation
class AppMotion {
  // ── Durations ────────────────────────────────────────────────────────────────
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration page = Duration(milliseconds: 480);

  // ── Curves (matches CSS cubic-bezier tokens) ─────────────────────────────────
  // --ease-out: cubic-bezier(0.16, 1, 0.3, 1)
  static const Curve easeOut = Cubic(0.16, 1.0, 0.3, 1.0);

  // --ease-in-out: cubic-bezier(0.45, 0, 0.55, 1)
  static const Curve easeInOut = Cubic(0.45, 0.0, 0.55, 1.0);

  // --ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1)
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1.0);

  // ── Prebuilt transition combos ───────────────────────────────────────────────
  // Standard interactive response (button press, toggle)
  static const Duration interactiveDuration = fast;
  static const Curve   interactiveCurve     = easeOut;

  // UI element enter/exit (sheet, dialog, menu)
  static const Duration enterDuration = base;
  static const Duration exitDuration  = fast;
  static const Curve   enterCurve     = easeOut;
  static const Curve   exitCurve      = easeInOut;

  // Page transitions
  static const Duration pageDuration = page;
  static const Curve   pageCurve     = easeOut;
}
