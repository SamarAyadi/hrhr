import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';

class NotificationsEmpty extends StatelessWidget {
  const NotificationsEmpty({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Glowing gradient circle ────────────────────────────────
            Container(
              width: 140.r,
              height: 140.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gradientMid.withValues(alpha: 0.3),
                    blurRadius: 50,
                    spreadRadius: 20,
                  ),
                  BoxShadow(
                    color:
                        AppColors.gradientStart.withValues(alpha: 0.15),
                    blurRadius: 80,
                    spreadRadius: 30,
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.gradientStart
                          .withValues(alpha: isDark ? 0.18 : 0.12),
                      AppColors.gradientMid
                          .withValues(alpha: isDark ? 0.18 : 0.12),
                      AppColors.gradientEnd
                          .withValues(alpha: isDark ? 0.18 : 0.12),
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 72.r,
                    height: 72.r,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: 32.r,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 32.h),

            Text(
              'You\'re All Caught Up!',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.heading,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 10.h),

            Text(
              'No notifications here yet. When someone interacts\nwith your WorkShot, it will show up here.',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color:
                    isDark ? WsColors.textSecondary : AppColors.hintText,
                height: 1.55,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
