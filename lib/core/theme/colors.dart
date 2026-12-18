import 'package:flutter/material.dart';

/// Vidhigya colour system: the single source of truth for every colour in
/// the app.
///
/// To re-theme the app, edit the values in this file. Every screen, widget
/// and the Material [ThemeData] (see theme.dart) read their colours from
/// here, so no screen keeps its own hex values.
///
/// Sections:
///   1. Official brand colours. Change these two to rebrand.
///   2. Primary (orange) scale: derived from the brand orange.
///   3. Secondary (purple) scale: derived from the brand purple.
///   4. Neutrals: backgrounds, text, borders.
///   5. Semantic: success / error / warning.
///   6. Special surfaces: dark media screens, decorative background.
///
/// Contrast notes (WCAG 2.x):
///   * White on [primary] is 2.95:1, enough only for large, bold labels
///     (buttons use 16px bold). For orange *text* on light backgrounds use
///     [primaryText] (4.5:1).
///   * White on [secondary] is 12.5:1; [secondary] text on white is 12.5:1.
///   * [textSecondary] on white is 5.2:1; [textHint] is for hints only.
class AppColors {
  AppColors._();

  // ── 1. Official brand colours ─────────────────────────────────────────────
  /// Vidhigya Orange, RGB(242, 111, 67). Primary actions and highlights.
  static const brandOrange = Color(0xFFF26F43);

  /// Vidhigya Purple, RGB(83, 6, 122). Secondary brand colour, hero cards.
  static const brandPurple = Color(0xFF53067A);

  // ── 2. Primary: orange ────────────────────────────────────────────────────
  /// CTA buttons, active/selected states, progress, highlights.
  static const primary = brandOrange;

  /// Pressed state and the darker end of orange gradients.
  static const primaryDark = Color(0xFFD95A2E);

  /// Accessible orange for text and links on light backgrounds (4.5:1).
  static const primaryText = Color(0xFFBF5835);

  /// Stronger orange tint: selected borders, rings, chart accents.
  static const primarySoft = Color(0xFFFBD5C6);

  /// Light orange tint: selected backgrounds, icon bubbles, badges.
  static const primaryLight = Color(0xFFFEF0EA);

  // ── 3. Secondary: purple ──────────────────────────────────────────────────
  /// Secondary buttons, hero cards, section accents, info states.
  static const secondary = brandPurple;

  /// Darker purple: the deep end of hero gradients.
  static const secondaryDark = Color(0xFF3A0456);

  /// Mid purple: gradient partner, "marked for review" in tests.
  static const secondaryMid = Color(0xFF7B2FA3);

  /// Light purple for text and icons on dark (purple or black) surfaces.
  static const secondaryOnDark = Color(0xFFD9B8EC);

  /// Stronger purple tint: chart bars, borders.
  static const secondarySoft = Color(0xFFE3CDEE);

  /// Light purple tint: tiles, grouped sections, chips.
  static const secondaryLight = Color(0xFFF4EBF8);

  // ── 4. Neutrals ───────────────────────────────────────────────────────────
  static const white = Color(0xFFFFFFFF);

  /// Primary background (screens, sheets, dialogs).
  static const background = Color(0xFFFFFFFF);

  /// Card and input surface.
  static const surface = Color(0xFFFFFFFF);

  /// Secondary background: grouped sections, app canvas, read-only fields.
  static const surfaceAlt = Color(0xFFF8F7FA);

  /// Slightly darker neutral: skeleton loaders, disabled fills.
  static const surfaceMuted = Color(0xFFEFECF1);

  /// Headings and primary text.
  static const textPrimary = Color(0xFF211B24);

  /// Body copy (a touch softer than headings).
  static const textBody = Color(0xFF3F3844);

  /// Secondary text, captions, inactive navigation.
  static const textSecondary = Color(0xFF716B75);

  /// Placeholder / hint text and decorative icons.
  static const textHint = Color(0xFF8A838E);

  /// Disabled text and icons.
  static const textDisabled = Color(0xFFB3ADB7);

  /// Default border and divider.
  static const border = Color(0xFFE9E4EC);

  /// Stronger border: inputs, unselected radio/checkbox outlines.
  static const borderStrong = Color(0xFFD6CFDB);

  /// Very light divider inside cards.
  static const divider = Color(0xFFF1EDF3);

  // ── 5. Semantic ───────────────────────────────────────────────────────────
  static const success = Color(0xFF16A36A);
  static const successDark = Color(0xFF0F7A4F);
  static const successLight = Color(0xFFE8F6EF);

  static const error = Color(0xFFD93636);
  static const errorDark = Color(0xFFA82626);
  static const errorLight = Color(0xFFFCEDED);

  static const warning = Color(0xFFE5A12A);

  /// Warning text on light backgrounds (warning itself is too light).
  static const warningDark = Color(0xFF8F5E0C);
  static const warningLight = Color(0xFFFDF5E5);

  /// Informational states use the secondary purple.
  static const info = secondary;
  static const infoLight = secondaryLight;

  // ── 6. Special surfaces ───────────────────────────────────────────────────
  /// Video players and the live room.
  static const darkBackground = Color(0xFF0E0B10);
  static const darkSurface = Color(0xFF1F1626);

  /// Decorative background circles (AppBackground).
  static const bgCircleCool = Color(0xFFF1E7F7);
  static const bgCircleWarm = Color(0xFFFDE8DF);

  /// Shadow tint used for soft, brand-tinted elevation.
  static const shadow = Color(0xFF2A0A3D);

  /// Elevation shadows, all derived from [shadow]. Keep them subtle.
  static const shadowSoft = Color(0x142A0A3D); // 8%: cards, list rows
  static const shadowMedium = Color(0x1F2A0A3D); // 12%: floating cards, nav
  static const shadowStrong = Color(0x292A0A3D); // 16%: hero cards, banners

  /// Orange glow under primary CTA buttons (brand orange at 28%).
  static const primaryShadow = Color(0x47F26F43);

  // ── Gradients ─────────────────────────────────────────────────────────────
  /// Hero / banner gradient (purple). Use sparingly.
  static const heroGradient = [secondary, secondaryDark];

  /// Primary CTA gradient (subtle orange).
  static const primaryGradient = [primary, primaryDark];
}
