import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Dark-premium color palette for the WorkShots feed.
/// Auth screens use a light lavender theme; WorkShots uses a
/// TikTok-style dark navy aesthetic matching the Figma screens.
abstract class WsColors {
  // ── Backgrounds ────────────────────────────────────────────────────────
  static const Color bg = Color(0xFF0D1117);
  static const Color surface = Color(0xFF141B29);
  static const Color card = Color(0xFF1C2434);
  static const Color inputBg = Color(0xFF1A2336);

  // ── Text ──────────────────────────────────────────────────────────────
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8895A8);
  static const Color textMuted = Color(0xFF4E5D6E);

  // ── Navigation ────────────────────────────────────────────────────────
  static const Color navBg = Color(0xFF080E1B);

  // ── Semantic ──────────────────────────────────────────────────────────
  static const Color openToWork = Color(0xFF2CC56F);
  static const Color topBarOverlay = Color(0x88080E1B);
  static const Color actionButtonBg = Color(0x50111827);
  static const Color divider = Color(0xFF1F2B3D);

  // ── Gradients ──────────────────────────────────────────────────────────

  /// Bottom overlay gradient — transparent → deep navy.
  /// Covers ~50 % of the card from the bottom for text readability.
  static const LinearGradient cardBottomGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 1.0],
    colors: [Colors.transparent, Color(0xF0080E1B)],
  );

  /// Top overlay gradient — subtle shadow for the glass top bar.
  static const LinearGradient cardTopGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x99080E1B), Colors.transparent],
  );

  // ── Re-exports ────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = AppColors.primaryGradient;
}
