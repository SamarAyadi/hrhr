import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Centralised spacing constants.
/// All values use [flutter_screenutil] so they scale across screen sizes.
abstract class AppSpacing {
  // ── Base scale ─────────────────────────────────────────────────────────
  static double get xs => 4.h;
  static double get sm => 8.h;
  static double get md => 16.h;
  static double get lg => 24.h;
  static double get xl => 32.h;
  static double get xxl => 48.h;
  static double get xxxl => 64.h;

  // ── Horizontal page padding ─────────────────────────────────────────────
  static double get pageHorizontal => 24.w;

  // ── Vertical section spacing ────────────────────────────────────────────
  static double get sectionVertical => 32.h;

  // ── Input / card internals ──────────────────────────────────────────────
  static double get inputVerticalPadding => 14.h;
  static double get inputHorizontalPadding => 16.w;
  static double get cardPadding => 24.h;

  // ── Border radii ────────────────────────────────────────────────────────
  static double get radiusSm => 8.r;
  static double get radiusMd => 12.r;
  static double get radiusLg => 16.r;
  static double get radiusXl => 24.r;
  static double get radiusFull => 100.r;

  // ── Icon sizes ──────────────────────────────────────────────────────────
  static double get iconSm => 16.r;
  static double get iconMd => 24.r;
  static double get iconLg => 32.r;

  // ── Button heights ──────────────────────────────────────────────────────
  static double get buttonHeight => 52.h;

  // ── Top-bar / status-bar helpers ────────────────────────────────────────
  static double get appBarHeight => 56.h;
}
