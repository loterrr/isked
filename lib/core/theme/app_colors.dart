import 'package:flutter/material.dart';

/// Playful Neo-Brutalist & Memphis Visual Design System Color Palette.
/// Features a strong deep navy anchor, warm cream surfaces, dark outlines,
/// and vibrant solid color blocks (Coral, Yellow, Teal, Pink, Blue, Red).
class AppColors {
  AppColors._();

  // ── Core Anchors & Surfaces ──────────────────────────────
  static const Color deepNavy = Color(
    0xFF131F33,
  ); // Primary anchoring dark background
  static const Color deepNavySurface = Color(
    0xFF1B2A42,
  ); // Slightly lighter navy for cards in dark mode
  static const Color warmCream = Color(
    0xFFFAF6EE,
  ); // Core warm off-white surface
  static const Color creamSurface = Color(
    0xFFFFFDF9,
  ); // Pure soft cream for card interiors
  static const Color darkOutline = Color(
    0xFF1E293B,
  ); // High-contrast border outline & shadow
  static const Color darkOutlineSoft = Color(0xFF334155);

  // ── Vibrant Color Blocks (Accents) ───────────────────────
  static const Color coralOrange = Color(
    0xFFFF5A36,
  ); // Primary vibrant action / highlight
  static const Color brightYellow = Color(
    0xFFFFC800,
  ); // Expressive energetic yellow
  static const Color tealMint = Color(0xFF00C9A7); // Fresh playful mint / teal
  static const Color pinkRose = Color(0xFFF46090); // Soft vibrant pink
  static const Color softBlue = Color(0xFF5C88DA); // Retro arcade blue
  static const Color mutedRed = Color(0xFFE05252); // Warning / alert red
  static const Color lavenderPurple = Color(
    0xFFA855F7,
  ); // Playful secondary purple

  // ── Text Tokens ──────────────────────────────────────────
  static const Color text = Color(0xFF1E293B); // Primary text on light surfaces
  static const Color textDark = Color(
    0xFFFAF6EE,
  ); // Primary text on dark navy surfaces
  static const Color textMuted = Color(0xFF64748B); // Secondary/supporting text
  static const Color textMutedDark = Color(
    0xFF94A3B8,
  ); // Supporting text on dark navy surfaces
  static const Color textLight = Color(0xFFFAF6EE); // Alias for textDark
  static const Color textLightMuted = Color(
    0xFF94A3B8,
  ); // Alias for textMutedDark

  // ── Surface & Border Aliases ─────────────────────────────
  static const Color background = warmCream;
  static const Color surface = creamSurface;
  static const Color primary = coralOrange;
  static const Color primarySoft = Color(0xFFFFEBE6);
  static const Color border = darkOutline;
  static const Color borderDark = Color(0xFF334155);
  static const Color primaryDark = coralOrange;
  static const Color primarySoftDark = Color(0xFF1E2A42);
  static const Color backgroundDark = deepNavy;
  static const Color surfaceDark = deepNavySurface;
  static const Color success = tealMint;
  static const Color successDark = Color(0xFF3AAF72);
  static const Color warning = brightYellow;
  static const Color danger = mutedRed;
  static const Color dangerDark = Color(0xFFE05050);

  // ── Event Color Palette ──────────────────────────────────
  static const List<Color> eventPalette = [
    coralOrange,
    brightYellow,
    tealMint,
    pinkRose,
    softBlue,
    lavenderPurple,
    mutedRed,
  ];

  static const List<Color> eventPaletteSoft = [
    Color(0xFFFFEBE6), // Coral soft
    Color(0xFFFFF7D6), // Yellow soft
    Color(0xFFE0FAF4), // Teal soft
    Color(0xFFFDE8F0), // Pink soft
    Color(0xFFE8EEFA), // Blue soft
    Color(0xFFF3E8FF), // Purple soft
    Color(0xFFFDE8E8), // Red soft
  ];

  static Color eventColor(int index) {
    return eventPalette[index % eventPalette.length];
  }

  static Color eventColorSoft(int index) {
    return eventPaletteSoft[index % eventPaletteSoft.length];
  }

  static const Map<String, int> categoryColorIndex = {
    'class': 0,
    'lecture': 0,
    'lab': 1,
    'laboratory': 1,
    'tutorial': 3,
    'seminar': 4,
    'workshop': 5,
    'meeting': 6,
    'shift': 2,
    'event': 3,
  };

  static Color colorForCategory(String? category, int fallbackIndex) {
    if (category != null &&
        categoryColorIndex.containsKey(category.toLowerCase())) {
      return eventPalette[categoryColorIndex[category.toLowerCase()]!];
    }
    return eventColor(fallbackIndex);
  }

  // ── Block Palette Helpers ────────────────────────────────
  static const List<Color> blockPalette = eventPalette;
  static const List<Color> blockPaletteSoft = eventPaletteSoft;

  static Color getBlockColor(int index) => eventColor(index);
  static Color getBlockColorSoft(int index) => eventColorSoft(index);
}
