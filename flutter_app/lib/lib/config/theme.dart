import 'package:flutter/material.dart';

/// AppTheme — two partners, two colors, deliberately balanced so neither
/// dominates the whole UI:
///   • MUST green (from the crest, #47B46B) — primary buttons / CTAs.
///   • Global Solutions indigo (from the wordmark, #243694) — links,
///     active nav state, focused fields. Present and visible, not a
///     once-per-screen footnote.
/// MUST's silver (#C0C0C0) is the dominant *structural* tone (borders,
/// neutral surfaces) and MUST's red (#E91414) is reserved strictly for
/// errors/destructive actions. No gradients, no decorative color.
class AppTheme {
  // ── MUST crest colors, exact values ─────────────────────────────────────
  static const Color mustRed = Color(0xFFE91414);
  static const Color mustGreen = Color(0xFF47B46B);
  static const Color mustSilver = Color(0xFFC0C0C0);

  // Primary action color: MUST green, deepened so white button labels
  // stay AA-compliant (the crest's exact green is too light for that
  // at full strength — see mustGreen above for the true brand swatch).
  static const Color primary = Color(0xFF317D4A);
  static const Color primaryDark = Color(0xFF255D38); // pressed state
  static const Color primaryMuted = Color(0xFFE7F5ED); // tints, selected rows

  // Secondary action color: Global Solutions indigo, exact value. Carries
  // links, the active nav item, and focused-field borders — a real,
  // recognizable presence, not removed and not the only color in charge.
  static const Color accent = Color(0xFF243694);
  static const Color accentDark = Color(0xFF1B2873);
  static const Color accentMuted = Color(0xFFEAEDF8);
  static const Color secondary = accent;

  static const Color ink = Color(0xFF1C1C1C); // primary text
  static const Color inkMuted = Color(0xFF5C5C5C); // secondary text
  static const Color inkFaint = Color(0xFF9A9A9A); // placeholders, hints

  static const Color surface = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF5F5F5); // app background — off the crest's silver
  static const Color border = Color(0xFFD9D9D9); // hairlines — derived from mustSilver
  static const Color borderStrong = mustSilver;

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // Status — used only to report real state, never decoratively.
  static const Color success = primary;
  static const Color successMuted = primaryMuted;
  static const Color warning = Color(0xFFB4790E);
  static const Color warningMuted = Color(0xFFFBF1E1);
  static const Color error = mustRed;
  static const Color errorMuted = Color(0xFFFCE6E6);
  static const Color info = accent;

  // Back-compat aliases (kept so existing call sites keep compiling)
  static const Color primaryBlue = primary;
  static const Color secondaryTeal = primary;
  static const Color accentGreen = primary;
  static const Color accentRed = error;
  static const Color neutralGray = canvas;
  static const Color lightGray = canvas;
  static const Color darkGray = ink;
  static const Color textMuted = inkMuted;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primary,
      scaffoldBackgroundColor: canvas,
      fontFamily: 'Segoe UI',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        brightness: Brightness.light,
        surface: surface,
        error: error,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        surfaceTintColor: surface,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: ink),
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: const BorderSide(color: border, width: 1),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: error, width: 1.5),
        ),
        hintStyle: const TextStyle(color: inkFaint, fontSize: 13),
        labelStyle: const TextStyle(color: ink, fontSize: 13),
        errorStyle: const TextStyle(color: error, fontSize: 11.5),
        helperStyle: const TextStyle(color: inkFaint, fontSize: 11.5),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: white,
          disabledBackgroundColor: mustSilver.withOpacity(0.55),
          disabledForegroundColor: white,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ).copyWith(
          overlayColor: WidgetStateProperty.all(Colors.white.withOpacity(0.08)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: border, width: 1),
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ).copyWith(
          overlayColor: WidgetStateProperty.all(accent.withOpacity(0.06)),
        ),
      ),

      // Flat design app-wide (see elevatedButtonTheme/cardTheme above) —
      // without this, FloatingActionButton/.extended (used on nursing,
      // appointments, etc.) falls back to Material's default elevation
      // (6, 12 when pressed) and shows a drop shadow no other button in
      // the app has.
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.5),
        displayMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.5),
        headlineSmall: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.3),
        titleLarge: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: ink),
        titleMedium: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: ink),
        titleSmall: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: ink),
        bodyLarge: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w400, color: ink, height: 1.4),
        bodyMedium: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, color: inkMuted, height: 1.4),
        bodySmall: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w400, color: inkFaint),
        labelLarge: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: inkMuted),
        labelSmall: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: inkFaint),
      ),

      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 1),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        behavior: SnackBarBehavior.floating,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: white,
        elevation: 0,
        surfaceTintColor: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: const BorderSide(color: border),
        ),
      ),

      // Mobile nav drawer — square corners app-wide (Material 3 defaults to
      // rounded leading corners, which is what was showing on the mobile
      // nav). Set once here instead of per-Drawer instantiation.
      drawerTheme: const DrawerThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        endShape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: white,
        surfaceTintColor: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: const Color(0xFF11131D),
    );
  }
}
