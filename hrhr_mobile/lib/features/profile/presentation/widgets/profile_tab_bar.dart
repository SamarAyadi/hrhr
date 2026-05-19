import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../profile_colors.dart';

/// Segmented tab bar matching Figma — pill container with three tabs.
/// Active tab has purple label + 3dp underline indicator.
class ProfileTabBar extends StatelessWidget {
  const ProfileTabBar({
    super.key,
    required this.activeIndex,
    required this.onTabChanged,
  });

  final int activeIndex;
  final void Function(int) onTabChanged;

  static const _labels = ['About', 'WorkShots', 'Information'];

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: pc.tabBarBg,
        borderRadius: BorderRadius.circular(50.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: pc.isDark ? 0.25 : 0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_labels.length, (i) {
          final isActive = i == activeIndex;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTabChanged(i),
              child: SizedBox(
                height: 46.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _labels[i],
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w500,
                        color: isActive
                            ? AppColors.gradientMid
                            : pc.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeInOut,
                      height: 3.h,
                      width: isActive ? 28.w : 0,
                      decoration: BoxDecoration(
                        gradient: isActive
                            ? AppColors.primaryGradient
                            : null,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
