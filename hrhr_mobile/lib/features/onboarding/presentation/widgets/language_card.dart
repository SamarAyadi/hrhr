import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

class LanguageCard extends StatelessWidget {
  const LanguageCard({
    super.key,
    required this.flag,
    required this.name,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String flag;
  final String name;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 17.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.gradientMid.withValues(alpha: isDark ? 0.15 : 0.07)
              : (isDark ? const Color(0xFF1C2434) : Colors.white),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected
                ? AppColors.gradientMid.withValues(alpha: 0.6)
                : (isDark
                    ? const Color(0xFF1F2B3D)
                    : Colors.black.withValues(alpha: 0.06)),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.gradientMid.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: isDark ? 0.0 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              flag,
              style: TextStyle(fontSize: 26.sp),
            ),
            SizedBox(width: 16.w),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.gradientMid
                    : (isDark ? Colors.white : AppColors.heading),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
