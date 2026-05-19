import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../search_colors.dart';

/// Style variants for [SearchChip].
enum SearchChipStyle {
  /// Recent search chip — outlined, with a search icon prefix.
  recent,

  /// Popular search chip — filled with subtle background, no prefix icon.
  popular,

  /// Active filter chip — gradient-bordered, with an "×" remove button.
  activeFilter,
}

/// Reusable chip used across the Search feature for recent queries,
/// popular searches, and active filter pills.
class SearchChip extends StatelessWidget {
  const SearchChip({
    super.key,
    required this.label,
    required this.style,
    this.onTap,
    this.onRemove,
  });

  final String label;
  final SearchChipStyle style;
  final VoidCallback? onTap;

  /// Only used when [style] == [SearchChipStyle.activeFilter].
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final sc = SearchColors.of(context);

    switch (style) {
      case SearchChipStyle.recent:
        return _RecentChip(label: label, sc: sc, onTap: onTap);
      case SearchChipStyle.popular:
        return _PopularChip(label: label, sc: sc, onTap: onTap);
      case SearchChipStyle.activeFilter:
        return _ActiveFilterChip(
          label: label, sc: sc, onTap: onTap, onRemove: onRemove,
        );
    }
  }
}

// ── Recent chip ───────────────────────────────────────────────────────────────

class _RecentChip extends StatelessWidget {
  const _RecentChip({
    required this.label,
    required this.sc,
    this.onTap,
  });

  final String label;
  final SearchColors sc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: sc.border),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_rounded,
              size: 14.r,
              color: sc.textSecondary,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: sc.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Popular chip ──────────────────────────────────────────────────────────────

class _PopularChip extends StatelessWidget {
  const _PopularChip({
    required this.label,
    required this.sc,
    this.onTap,
  });

  final String label;
  final SearchColors sc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: sc.chipBg,
          border: Border.all(color: sc.chipBorder),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: sc.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ── Active filter chip ────────────────────────────────────────────────────────

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({
    required this.label,
    required this.sc,
    this.onTap,
    this.onRemove,
  });

  final String label;
  final SearchColors sc;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(
          left: 12.w,
          right: 6.w,
          top: 6.h,
          bottom: 6.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.gradientMid.withValues(alpha: sc.isDark ? 0.15 : 0.08),
          border: Border.all(
            color: AppColors.gradientMid.withValues(alpha: 0.4),
          ),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: sc.isDark
                    ? Colors.white
                    : AppColors.gradientMid,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 4.w),
            GestureDetector(
              onTap: onRemove,
              child: Icon(
                Icons.close_rounded,
                size: 14.r,
                color: sc.isDark ? Colors.white70 : AppColors.gradientMid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
