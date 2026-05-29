import 'package:flutter/material.dart';

class AppRadius {
  static const double none  = 0;
  static const double xs    = 4;
  static const double sm    = 6;
  static const double md    = 8;
  static const double lg    = 12;   // Buttons, inputs (Apple HIG)
  static const double xl    = 16;
  static const double x2l   = 18;   // Cards (Apple HIG)
  static const double x3l   = 24;
  static const double pill  = 999;

  // BorderRadius shorthands
  static const BorderRadius brNone  = BorderRadius.all(Radius.circular(none));
  static const BorderRadius brXs    = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius brSm    = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius brMd    = BorderRadius.all(Radius.circular(md));
  static const BorderRadius brLg    = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius brXl    = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius brX2l   = BorderRadius.all(Radius.circular(x2l));
  static const BorderRadius brX3l   = BorderRadius.all(Radius.circular(x3l));
  static const BorderRadius brPill  = BorderRadius.all(Radius.circular(pill));
}
