import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';

/// 3-column lazy grid of WorkShot thumbnails — matches Figma WorkShots tab.
class WorkshotsGridTab extends StatelessWidget {
  const WorkshotsGridTab({
    super.key,
    required this.workshots,
  });

  final List<WorkshotPreviewModel> workshots;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    if (workshots.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(top: 60.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.videocam_off_rounded,
                size: 48.r,
                color: pc.textMuted,
              ),
              SizedBox(height: 12.h),
              Text(
                'No WorkShots yet',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: pc.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 100.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
        childAspectRatio: 9 / 16,
      ),
      itemCount: workshots.length,
      itemBuilder: (context, index) =>
          _WorkshotThumb(workshot: workshots[index]),
    );
  }
}

class _WorkshotThumb extends StatelessWidget {
  const _WorkshotThumb({required this.workshot});

  final WorkshotPreviewModel workshot;

  String _formatViews(int v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Thumbnail ─────────────────────────────────────────────────
          Image.network(
            workshot.thumbnailUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: AppColors.gradientMid.withValues(alpha: 0.15),
              child: Icon(
                Icons.play_circle_outline_rounded,
                color: AppColors.gradientMid,
                size: 28.r,
              ),
            ),
          ),

          // ── Gradient overlay ──────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 48.h,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0xCC000000),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Duration badge (top-right) ────────────────────────────────
          Positioned(
            top: 6.h,
            right: 6.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                workshot.duration,
                style: GoogleFonts.poppins(
                  fontSize: 9.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // ── Views + likes (bottom) ────────────────────────────────────
          Positioned(
            bottom: 6.h,
            left: 6.w,
            right: 6.w,
            child: Row(
              children: [
                Icon(
                  Icons.play_arrow_rounded,
                  size: 11.r,
                  color: Colors.white70,
                ),
                SizedBox(width: 2.w),
                Text(
                  _formatViews(workshot.views),
                  style: GoogleFonts.poppins(
                    fontSize: 9.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.favorite_rounded,
                  size: 10.r,
                  color: Colors.pinkAccent,
                ),
                SizedBox(width: 2.w),
                Text(
                  _formatViews(workshot.likes),
                  style: GoogleFonts.poppins(
                    fontSize: 9.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
