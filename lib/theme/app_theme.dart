import 'package:flutter/material.dart';

/// The whole app in the Teacher-app style the owner asked for:
/// very light lavender background, white cards with a very light
/// pastel tint, large rounded corners, soft shadows, bold black
/// titles, grey subtitles, and colored icons in colored rounded
/// squares. The sidebar is LIGHT (white) to match — the dark navy
/// sidebar clashed with the light theme. No gradients anywhere —
/// flat colors, soft shadows, and clean spacing do the work.
class AppTheme {
  // Light sidebar (white) with pastel purple active state.
  static const sidebarBg = Colors.white;
  // Light purple tint behind the active menu item.
  static const sidebarActiveBg = Color(0xFFF3EFFF);
  // Purple text/icon for the active menu item.
  static const sidebarActiveText = primary;
  static const sidebarText = Color(0xFF64748B);
  static const sidebarTitle = Color(0xFF0F172A);

  // Content area (very light lavender, like the Teacher app).
  static const background = Color(0xFFF5F6FA);
  static const cardBg = Colors.white;
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE5E9F0);

  // Solid purple of the welcome hero card (flat, no gradient).
  static const heroPurple = Color(0xFF7C6CF0);

  // One consistent radius and shadow style.
  // Large cards (Quick Access, product cards) use cardRadius.
  static const double cardRadius = 24;
  static const double radius = 16;
  static const double radiusSmall = 12;

  /// Soft neutral shadow for white panels.
  static BoxShadow get softShadow => BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 14,
        offset: const Offset(0, 4),
      );

  /// Colored glow shadow for a flat solid card of [color].
  static BoxShadow glowShadow(Color color) => BoxShadow(
        color: color.withValues(alpha: 0.35),
        blurRadius: 18,
        offset: const Offset(0, 8),
      );

  /// Very light pastel tint of [color] on white — the background
  /// of Teacher-style cards (Quick Access, product tiles).
  static Color pastel(Color color) => Color.alphaBlend(
        color.withValues(alpha: 0.07),
        Colors.white,
      );

  // Primary action (Add New button, form buttons).
  static const primary = Color(0xFF7C3AED);
  static const primaryDark = Color(0xFF6D28D9);

  // Light auth palette — the owner's login/signup direction, now
  // light: very light lavender base, mint green + cyan accents
  // (gradient button + logo tile kept), frosted white glass card.
  // Only the auth entry screens use these; the app itself stays
  // light Teacher style.
  static const authGreen = Color(0xFF00D6A0);
  static const authCyan = Color(0xFF20C9E8);
  // Deeper mint for small text on light (the bright mint is too
  // pale to read as body/label text on white).
  static const authGreenDeep = Color(0xFF009E7A);
  static const authLight = Color(0xFFF5F6FA);
  static const authCard = Color(0xFFFFFFFF);
  static const authInkOnGradient = Color(0xFF06201D);
  // Soft pastel blobs for the animated auth background.
  static const authBlobMint = Color(0xFF8FE8CF);
  static const authBlobCyan = Color(0xFF9BDDF2);
  static const authBlobPurple = Color(0xFFD6C8FB);

  // Colorful stat cards (FLAT solid backgrounds, white text + icons).
  static const cardGreen = Color(0xFF22C55E);
  static const cardBlue = Color(0xFF3B82F6);
  static const cardLightGreen = Color(0xFF84CC16);
  static const cardOrange = Color(0xFFF97316);
  static const cardPurple = Color(0xFFA855F7);
  static const cardTeal = Color(0xFF14B8A6);
  static const cardPink = Color(0xFFEC4899);

  // Kept for existing widgets / status colours.
  static const danger = Color(0xFFDC2626);
  static const amber = Color(0xFFD97706);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }
}
