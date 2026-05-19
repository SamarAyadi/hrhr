import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Centralised typography using Poppins (Google Fonts).
/// All sizes are responsive via [flutter_screenutil].
abstract class AppTypography {
  // ── Font family ─────────────────────────────────────────────────────────
  static TextStyle get _base => GoogleFonts.poppins(
        color: AppColors.bodyText,
        letterSpacing: 0,
      );

  // ── Display ─────────────────────────────────────────────────────────────
  static TextStyle get displayLg => _base.copyWith(
        fontSize: 48.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.heading,
        height: 1.2,
      );

  static TextStyle get displayMd => _base.copyWith(
        fontSize: 36.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.heading,
        height: 1.25,
      );

  // ── Heading ──────────────────────────────────────────────────────────────
  static TextStyle get h1 => _base.copyWith(
        fontSize: 30.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.heading,
        height: 1.3,
      );

  static TextStyle get h2 => _base.copyWith(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.heading,
        height: 1.35,
      );

  static TextStyle get h3 => _base.copyWith(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.heading,
        height: 1.4,
      );

  static TextStyle get h4 => _base.copyWith(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.heading,
        height: 1.4,
      );

  // ── Body ─────────────────────────────────────────────────────────────────
  static TextStyle get bodyLg => _base.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        height: 1.6,
      );

  static TextStyle get bodyMd => _base.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        height: 1.6,
      );

  static TextStyle get bodySm => _base.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        height: 1.6,
      );

  // ── Label ────────────────────────────────────────────────────────────────
  static TextStyle get labelLg => _base.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get labelMd => _base.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get labelSm => _base.copyWith(
        fontSize: 10.sp,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  // ── Button ───────────────────────────────────────────────────────────────
  static TextStyle get buttonLg => _base.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.3,
      );

  static TextStyle get buttonMd => _base.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.2,
      );

  // ── Link ─────────────────────────────────────────────────────────────────
  static TextStyle get link => _base.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.gradientMid,
        decoration: TextDecoration.none,
      );

  // ── Caption / hint ───────────────────────────────────────────────────────
  static TextStyle get caption => _base.copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: AppColors.hintText,
        height: 1.5,
      );
}
