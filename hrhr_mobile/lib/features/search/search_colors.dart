import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Adaptive color palette for the Search feature.
///
/// All colors are derived from the current [Theme.of(context).brightness]
/// so the Search UI automatically switches between dark and light mode
/// without any hardcoded values in the widget tree.
///
/// Usage:
/// ```dart
/// final sc = SearchColors.of(context);
/// Container(color: sc.surface)
/// ```
class SearchColors {
  const SearchColors._({
    required this.bg,
    required this.surface,
    required this.card,
    required this.inputBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.chipBg,
    required this.chipBorder,
    required this.divider,
    required this.isDark,
  });

  final Color bg;
  final Color surface;
  final Color card;
  final Color inputBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color chipBg;
  final Color chipBorder;
  final Color divider;
  final bool isDark;

  factory SearchColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? _dark : _light;
  }

  // ── Dark ──────────────────────────────────────────────────────────────────

  static const _dark = SearchColors._(
    bg: Color(0xFF0D1117),
    surface: Color(0xFF141B29),
    card: Color(0xFF1C2434),
    inputBg: Color(0xFF1A2336),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF8895A8),
    textMuted: Color(0xFF4E5D6E),
    border: Color(0xFF2A3547),
    chipBg: Color(0xFF1C2434),
    chipBorder: Color(0xFF2A3547),
    divider: Color(0xFF1F2B3D),
    isDark: true,
  );

  // ── Light ─────────────────────────────────────────────────────────────────

  static const _light = SearchColors._(
    bg: AppColors.background,
    surface: Colors.white,
    card: Colors.white,
    inputBg: Colors.white,
    textPrimary: AppColors.heading,
    textSecondary: AppColors.hintText,
    textMuted: Color(0xFF98A2B3),
    border: AppColors.border,
    chipBg: Color(0xFFF2F4F7),
    chipBorder: AppColors.border,
    divider: AppColors.border,
    isDark: false,
  );
}
