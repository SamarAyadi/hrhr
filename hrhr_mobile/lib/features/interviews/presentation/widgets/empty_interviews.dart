import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

/// Empty state shown when a tab has no interviews — matches Figma.
class EmptyInterviews extends StatelessWidget {
  const EmptyInterviews({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 32.h),
          // Glow circle with calendar icon
          Container(
            width: 120.r,
            height: 120.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gradientMid.withValues(alpha: 0.06),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gradientStart.withValues(alpha: 0.18),
                  blurRadius: 40.r,
                  spreadRadius: 8.r,
                ),
                BoxShadow(
                  color: AppColors.gradientEnd.withValues(alpha: 0.14),
                  blurRadius: 24.r,
                  spreadRadius: 4.r,
                ),
              ],
              border: Border.all(
                color: AppColors.gradientMid.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gradientMid.withValues(alpha: 0.08),
                ),
                child: Center(
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) =>
                        AppColors.primaryGradient.createShader(bounds),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      size: 36.r,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 28.h),
          Text(
            'No Interviews Yet',
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A3E),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'Your interviews will appear here when you\nreceive interview requests.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: const Color(0xFF9CA3AF),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
