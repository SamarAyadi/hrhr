import 'package:flutter/material.dart';

/// All brand colors sourced directly from Figma.
abstract class AppColors {
  // ── Primary gradient stops ────────────────────────────────────────────────
  /// 0 % stop: vivid pink-purple
  static const Color gradientStart = Color(0xFFF530FF);

  /// 51 % stop: electric indigo
  static const Color gradientMid = Color(0xFF5334FE);

  /// 100 % stop: sky blue
  static const Color gradientEnd = Color(0xFF35D1FF);

  /// Convenience [LinearGradient] for the primary brand gradient (left → right)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: [0.0, 0.51, 1.0],
    colors: [gradientStart, gradientMid, gradientEnd],
  );

  /// Same gradient running top → bottom (used for backgrounds / cards)
  static const LinearGradient primaryGradientVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.51, 1.0],
    colors: [gradientStart, gradientMid, gradientEnd],
  );

  /// Very soft pastel version of the brand gradient — used for the
  /// AuthToggle container background so the white pill pops clearly.
  static const LinearGradient softToggleGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: [0.0, 0.5, 1.0],
    colors: [
      Color(0xFFF9D5FF), // very light pink
      Color(0xFFE5DFFF), // very light indigo
      Color(0xFFD5F0FF), // very light sky
    ],
  );

  // ── Dark text / navy gradient stops ──────────────────────────────────────
  /// 0 % and 50 % stop: deep navy
  static const Color darkNavy = Color(0xFF101828);

  /// 100 % stop: pure black
  static const Color darkBlack = Color(0xFF000000);

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.5, 1.0],
    colors: [darkNavy, darkNavy, darkBlack],
  );

  // ── Semantic / UI colors ──────────────────────────────────────────────────
  /// Main heading color (Figma spec)
  static const Color heading = darkNavy;

  /// Body text — slightly lighter than heading
  static const Color bodyText = Color(0xFF344054);

  /// Muted / hint text
  static const Color hintText = Color(0xFF667085);

  /// Scaffold / page background — very light lavender matching auth Figma frames
  static const Color background = Color(0xFFEEEBF6);

  /// White — card surfaces, input fills
  static const Color surface = Color(0xFFFFFFFF);

  /// Dividers and borders
  static const Color border = Color(0xFFE4E7EC);

  /// Input field border (focused)
  static const Color inputBorderFocus = gradientMid;

  /// Error red
  static const Color error = Color(0xFFF04438);

  /// Success green
  static const Color success = Color(0xFF12B76A);

  /// Link / interactive blue (used for "Sign Up", "Contact Support", etc.)
  static const Color linkBlue = Color(0xFF5334FE);
}
