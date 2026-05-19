import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../../core/constants/app_colors.dart';

/// Full-screen blurred overlay shown while a WorkShot is uploading.
///
/// Sits above all content and disables interaction behind it.
/// Shows a gradient circular progress ring + percentage text.
class UploadProgressOverlay extends StatelessWidget {
  const UploadProgressOverlay({
    super.key,
    required this.progress,
    this.label = 'Uploading WorkShot…',
  });

  /// Upload progress 0.0–1.0.
  final double progress;

  final String label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Blur backdrop ──────────────────────────────────────────────
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: Colors.black.withValues(alpha: 0.65)),
          ),
        ),

        // ── Content ────────────────────────────────────────────────────
        Center(
          child: Container(
            width: 220.w,
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
            decoration: BoxDecoration(
              color: const Color(0xFF141B29).withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gradientMid.withValues(alpha: 0.2),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Circular progress ring with gradient sheen via ShaderMask
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) =>
                      AppColors.primaryGradient.createShader(bounds),
                  child: CircularPercentIndicator(
                    radius: 52.r,
                    lineWidth: 6.r,
                    percent: progress.clamp(0.0, 1.0),
                    center: Text(
                      '${(progress * 100).toInt()}%',
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    progressColor: AppColors.gradientMid,
                    backgroundColor:
                        Colors.white.withValues(alpha: 0.08),
                    circularStrokeCap: CircularStrokeCap.round,
                    animateFromLastPercent: true,
                    animation: true,
                    animationDuration: 200,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 6.h),
                Text(
                  'Please keep the app open',
                  style: GoogleFonts.poppins(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
