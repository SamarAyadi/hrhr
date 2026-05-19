import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

const _tabs = [
  'Pending',
  'Upcoming',
  'Canceled',
  'Rejected',
  'Completed',
];

/// Horizontal scrollable tab bar for interview status filtering.
/// Matches Figma: active tab has gradient text + gradient underline indicator.
class InterviewTabs extends StatelessWidget {
  const InterviewTabs({
    super.key,
    required this.activeIndex,
    required this.onTabChanged,
  });

  final int activeIndex;
  final void Function(int) onTabChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final isActive = i == activeIndex;
          return GestureDetector(
            onTap: () => onTabChanged(i),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  isActive
                      ? ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) =>
                              AppColors.primaryGradient.createShader(bounds),
                          child: Text(
                            _tabs[i],
                            style: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          _tabs[i],
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                  SizedBox(height: 4.h),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 2.h,
                    width: isActive ? _tabTextWidth(_tabs[i]) : 0,
                    decoration: BoxDecoration(
                      gradient:
                          isActive ? AppColors.primaryGradient : null,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  double _tabTextWidth(String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    return painter.width;
  }
}
