// Design tokens — z-index / elevation scale
// In Flutter: maps to Material elevation or manual Stack ordering
class AppZIndex {
  static const int base     = 0;
  static const int elevated = 10;
  static const int sticky   = 20;
  static const int overlay  = 30;
  static const int modal    = 40;
  static const int toast    = 50;
  static const int tooltip  = 60;

  // Flutter Material elevation equivalents (approximate)
  static const double elevationBase     = 0;
  static const double elevationCard     = 1;   // elevated
  static const double elevationAppBar   = 4;
  static const double elevationDrawer   = 16;  // overlay
  static const double elevationModal    = 24;  // modal
  static const double elevationToast    = 32;  // toast / snackbar
}
