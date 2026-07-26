import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MeshTalk design tokens — Dart mirror of tokens.css (Midnight / Atmospheric).
/// All colours use Color.fromARGB or equivalent; no inline magic numbers in widgets.
/// Reference tokens by name, never hardcode values.
abstract final class MeshTokens {
  // ── Paper ──────────────────────────────────────────────────────────────
  static const Color paper      = Color(0xFF090E14); // oklch(10% 0.010 240)
  static const Color paper1     = Color(0xFF0D131A); // card surface
  static const Color paper2     = Color(0xFF111820); // elevated
  static const Color paper3     = Color(0xFF172030); // hover

  // ── Ink ────────────────────────────────────────────────────────────────
  static const Color ink        = Color(0xFFF0F3F8); // primary
  static const Color ink2       = Color(0xFFACBACC); // secondary
  static const Color ink3       = Color(0xFF6E7E91); // muted
  static const Color inkDisabled= Color(0xFF3A4A5A); // disabled

  // ── Accent (cyan-blue, mesh signal) ───────────────────────────────────
  static const Color accent     = Color(0xFF3ED8E8); // oklch(72% 0.18 220)
  static const Color accentDim  = Color(0xFF2494A8);
  static const Color accentGlow = Color(0x403ED8E8); // 25% alpha

  // ── Status ─────────────────────────────────────────────────────────────
  static const Color success    = Color(0xFF3ECB7A);
  static const Color warning    = Color(0xFFE8C040);
  static const Color error      = Color(0xFFCF4848);

  // ── Channel palette ────────────────────────────────────────────────────
  static const Color chCyan     = Color(0xFF3ED8E8);
  static const Color chPurple   = Color(0xFF9B6FE0);
  static const Color chGreen    = Color(0xFF3ECB7A);
  static const Color chOrange   = Color(0xFFE8913A);
  static const Color chRose     = Color(0xFFCF4862);

  static const List<Color> channelColors = [
    chCyan, chPurple, chGreen, chOrange, chRose,
  ];

  // ── Border ─────────────────────────────────────────────────────────────
  static const Color border     = Color(0xFF1E2A38);

  // ── Spacing (4pt scale) ────────────────────────────────────────────────
  static const double sp1  =  4.0;
  static const double sp2  =  8.0;
  static const double sp3  = 12.0;
  static const double sp4  = 16.0;
  static const double sp5  = 20.0;
  static const double sp6  = 24.0;
  static const double sp8  = 32.0;
  static const double sp10 = 40.0;
  static const double sp12 = 48.0;
  static const double sp16 = 64.0;

  // ── Radius ─────────────────────────────────────────────────────────────
  static const double radiusSm  =  6.0;
  static const double radiusMd  = 10.0;
  static const double radiusLg  = 16.0;
  static const double radiusXl  = 24.0;
  static const double radiusFull = 9999.0;

  // ── Motion ─────────────────────────────────────────────────────────────
  static const Duration durFast = Duration(milliseconds: 150);
  static const Duration durMed  = Duration(milliseconds: 300);
  static const Duration durSlow = Duration(milliseconds: 500);
  static const Curve easeOut   = Curves.easeOutCubic;
  static const Curve easeIn    = Curves.easeInCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
}

/// MeshTalk ThemeData factory.
abstract final class MeshTalkTheme {
  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);

    final textTheme = GoogleFonts.spaceGrostekTextTheme(base.textTheme).copyWith(
      displayLarge:   _t(30, FontWeight.w700, MeshTokens.ink),
      displayMedium:  _t(24, FontWeight.w700, MeshTokens.ink),
      displaySmall:   _t(20, FontWeight.w600, MeshTokens.ink),
      headlineMedium: _t(17, FontWeight.w600, MeshTokens.ink),
      headlineSmall:  _t(15, FontWeight.w600, MeshTokens.ink),
      titleLarge:     _t(15, FontWeight.w600, MeshTokens.ink),
      titleMedium:    _t(14, FontWeight.w500, MeshTokens.ink),
      bodyLarge:      _t(15, FontWeight.w400, MeshTokens.ink),
      bodyMedium:     _t(13, FontWeight.w400, MeshTokens.ink2),
      bodySmall:      _t(11, FontWeight.w400, MeshTokens.ink3),
      labelLarge:     _t(13, FontWeight.w600, MeshTokens.ink),
      labelSmall:     _t(11, FontWeight.w500, MeshTokens.ink3),
    );

    return base.copyWith(
      scaffoldBackgroundColor: MeshTokens.paper,
      colorScheme: ColorScheme.dark(
        primary:          MeshTokens.accent,
        onPrimary:        MeshTokens.paper,
        secondary:        MeshTokens.accentDim,
        onSecondary:      MeshTokens.ink,
        surface:          MeshTokens.paper1,
        onSurface:        MeshTokens.ink,
        surfaceContainerHighest: MeshTokens.paper2,
        outline:          MeshTokens.border,
        error:            MeshTokens.error,
        onError:          MeshTokens.ink,
      ),
      textTheme: textTheme,
      cardTheme: CardTheme(
        color: MeshTokens.paper1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MeshTokens.radiusLg),
          side: const BorderSide(color: MeshTokens.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MeshTokens.paper1,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: MeshTokens.sp4,
          vertical: MeshTokens.sp3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
          borderSide: const BorderSide(color: MeshTokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
          borderSide: const BorderSide(color: MeshTokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
          borderSide: const BorderSide(color: MeshTokens.accent, width: 2),
        ),
        hintStyle: _t(15, FontWeight.w400, MeshTokens.ink3),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MeshTokens.accent,
          foregroundColor: MeshTokens.paper,
          textStyle: _t(15, FontWeight.w600, MeshTokens.paper),
          padding: const EdgeInsets.symmetric(
            horizontal: MeshTokens.sp6,
            vertical: MeshTokens.sp3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
          ),
          elevation: 0,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: MeshTokens.border,
        thickness: 1,
        space: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MeshTokens.paper,
        foregroundColor: MeshTokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: MeshTokens.paper1,
        selectedItemColor: MeshTokens.accent,
        unselectedItemColor: MeshTokens.ink3,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  static TextStyle _t(double size, FontWeight weight, Color color) =>
      TextStyle(fontSize: size, fontWeight: weight, color: color);
}
