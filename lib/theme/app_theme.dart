import 'package:flutter/material.dart';

/// Professional pharmacy dashboard look, from the reference designs:
/// dark navy sidebar, white content area, colorful FLAT solid stat
/// cards, plus the Teacher-app dashboard style: very light lavender
/// background, a solid purple welcome hero card, and pastel Quick
/// Access cards. No gradients anywhere — flat colors, soft shadows,
/// and clean spacing do the work.
class AppTheme {
  // Sidebar (very dark navy) + active pill (purple).
  static const sidebarBg = Color(0xFF1A2340);
  // Slightly darker flat tone for the logo area, for depth.
  static const sidebarBgDeep = Color(0xFF141C33);
  static const sidebarActive = Color(0xFF6D5DF6);
  static const sidebarText = Color(0xFFB9C0D4);
  static const sidebarTitle = Colors.white;

  // Content area (very light lavender, like the Teacher app).
  static const background = Color(0xFFF5F6FA);
  static const cardBg = Colors.white;
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE5E9F0);

  // Solid purple of the welcome hero card (flat, no gradient).
  static const heroPurple = Color(0xFF7C6CF0);

  // One consistent radius and shadow style.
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

  // Primary action (Add New button, form buttons).
  static const primary = Color(0xFF7C3AED);
  static const primaryDark = Color(0xFF6D28D9);

  // Colorful stat cards (FLAT solid backgrounds, white text + icons).
  static const cardGreen = Color(0xFF22C55E);
  static const cardBlue = Color(0xFF3B82F6);
  static const cardLightGreen = Color(0xFF84CC16);
  static const cardOrange = Color(0xFFF97316);
  static const cardPurple = Color(0xFFA855F7);
  static const cardTeal = Color(0xFF14B8A6);
  static const cardPink = Color(0xFFEC4899);

  // Kept for existing widgets / status colours.
  static const teal = Color(0xFF0F766E);
  static const tealLight = Color(0xFF14B8A6);
  static const tealSoft = Color(0xFFE6F4F2);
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
        backgroundColor: sidebarBg,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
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
