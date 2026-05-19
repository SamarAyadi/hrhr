import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';

class EmptyChatsWidget extends StatelessWidget {
  const EmptyChatsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Glowing gradient circle ──────────────────────────────────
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
                    color: AppColors.gradientStart.withValues(alpha: 0.15),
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
                      Icons.chat_bubble_outline_rounded,
                      color: Colors.white,
                      size: 32.r,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 32.h),

            Text(
              'No Conversations Yet',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.heading,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 10.h),

            Text(
              'Your chats will appear here when you match with candidates or receive interview requests.',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: isDark ? WsColors.textSecondary : AppColors.hintText,
                height: 1.55,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 32.h),

            // ── Explore Companies CTA ────────────────────────────────────
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                height: 52.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(26.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gradientMid.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Explore Companies',
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
