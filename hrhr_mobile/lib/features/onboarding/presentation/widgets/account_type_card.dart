import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

class AccountTypeCard extends StatelessWidget {
  const AccountTypeCard({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final String label;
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
        height: 140.h,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.gradientMid.withValues(alpha: isDark ? 0.15 : 0.07)
              : (isDark ? const Color(0xFF1C2434) : const Color(0xFFF5F3FF)),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: isSelected
                ? AppColors.gradientMid.withValues(alpha: 0.6)
                : (isDark
                    ? const Color(0xFF1F2B3D)
                    : Colors.black.withValues(alpha: 0.05)),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.gradientMid.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: isDark ? 0.0 : 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48.r,
              color: isSelected
                  ? AppColors.gradientMid
                  : (isDark ? Colors.white : AppColors.darkNavy),
            ),
            SizedBox(height: 12.h),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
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
