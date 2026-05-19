import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/search_models.dart';
import '../../search_colors.dart';

/// 3-column grid thumbnail for WorkShot results and popular WorkShots.
///
/// Shows a cover image with:
///   • Top-right: duration badge
///   • Bottom-left: view count
///   • Bottom-right: like count
class WorkshotGridItem extends StatelessWidget {
  const WorkshotGridItem({
    super.key,
    required this.workshot,
    this.onTap,
  });

  final SearchWorkshotModel workshot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sc = SearchColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Thumbnail ─────────────────────────────────────────────
            Image.network(
              workshot.thumbnailUrl,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : Container(
                      color: sc.card,
                      child: Center(
                        child: SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF5334FE),
                          ),
                        ),
                      ),
                    ),
              errorBuilder: (_, __, ___) => Container(
                color: sc.card,
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  color: sc.textMuted,
                  size: 28.r,
                ),
              ),
            ),

            // ── Bottom gradient overlay ────────────────────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.5, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
            ),

            // ── Duration badge (top-right) ────────────────────────────
            Positioned(
              top: 6.h,
              right: 6.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  workshot.duration,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // ── Stats row (bottom) ────────────────────────────────────
            Positioned(
              bottom: 6.h,
              left: 6.w,
              right: 6.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatBadge(
                    icon: Icons.remove_red_eye_outlined,
                    value: _fmt(workshot.views),
                  ),
                  _StatBadge(
                    icon: Icons.favorite_border_rounded,
                    value: _fmt(workshot.likes),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.icon, required this.value});
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.r, color: Colors.white70),
          SizedBox(width: 3.w),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 9.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
