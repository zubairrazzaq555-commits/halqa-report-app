/// Application-wide constants.
class AppConstants {
  AppConstants._();

  // ── App Info ────────────────────────────────────────────
  static const String appName = 'Monthly Reporting';
  static const String appVersion = '1.0.0';

  // ── API / Firebase ──────────────────────────────────────
  // Placeholder — will be populated in the Firebase milestone.

  // ── Layout ──────────────────────────────────────────────
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // ── Spacing ─────────────────────────────────────────────
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;
  static const double spacingXxl = 48;

  // ── Border Radius ───────────────────────────────────────
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;

  // ── Animation Durations ─────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
}
