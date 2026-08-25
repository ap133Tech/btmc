// lib/core/theme/app_colors.dart

import 'package:material_ui/material_ui.dart';

/// Centralised brand palette for the BTMS app.
///
/// These are the raw brand colours that read well on both light and dark
/// surfaces. Screens should prefer semantic colours from `Theme.of(context)`
/// (via [ColorScheme]) and only reach for these constants when a branded
/// gradient / accent is explicitly required.
abstract class AppColors {
  // ── Brand core ────────────────────────────────────────────────────────
  static const brandDark = Color(0xFF0F172A); // Deep slate (seed)
  static const brandMid = Color(0xFF1E293B); // Slate 800
  static const accent = Color(0xFF38BDF8); // Sky 400
  static const accentDeep = Color(0xFF0EA5E9); // Sky 500

  // ── Accent palette used across action cards / categories ──────────────
  static const indigo = Color(0xFF6366F1);
  static const emerald = Color(0xFF10B981);
  static const amber = Color(0xFFF59E0B);
  static const pink = Color(0xFFEC4899);

  // ── Status colours ────────────────────────────────────────────────────
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFDC2626);
  static const info = Color(0xFF2563EB);
  static const neutral = Color(0xFF64748B);

  // ── Light surfaces ────────────────────────────────────────────────────
  static const lightBackground = Color(0xFFF1F5F9); // Slate 100
  static const lightSurface = Colors.white;

  // ── Dark surfaces ─────────────────────────────────────────────────────
  static const darkBackground = Color(0xFF0B1120); // Slightly darker than seed
  static const darkSurface = Color(0xFF1E293B); // Slate 800

  // ── Gradients ─────────────────────────────────────────────────────────
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandDark, brandMid],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentDeep],
  );
}
