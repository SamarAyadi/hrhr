import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../models/workshot_model.dart';
import '../ws_colors.dart';
import 'gradient_bottom_sheet.dart';

/// Opens a draggable profile preview sheet for the given [workshot].
/// Matches the Figma "WorkShots-1" screen exactly.
void showProfilePreviewSheet(BuildContext context, WorkshotModel workshot) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.62,
      minChildSize: 0.40,
      maxChildSize: 0.92,
      expand: false,
      builder: (ctx, scrollController) => _ProfilePreviewContent(
        workshot: workshot,
        scrollController: scrollController,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────

class _ProfilePreviewContent extends StatelessWidget {
  const _ProfilePreviewContent({
    required this.workshot,
    required this.scrollController,
  });

  final WorkshotModel workshot;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final w = workshot;

    return GradientBottomSheet(
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 32.h),
        child: Column(
          children: [
            // ── Avatar ──────────────────────────────────────────────
            _LargeAvatar(workshot: w),
            SizedBox(height: 14.h),

            // ── Name ────────────────────────────────────────────────
            Text(
              w.fullName,
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: WsColors.textPrimary,
              ),
            ),
            SizedBox(height: 4.h),

            // ── Headline ────────────────────────────────────────────
            Text(
              w.headline,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: WsColors.textSecondary,
              ),
            ),
            SizedBox(height: 12.h),

            // ── "Open to work" badge ─────────────────────────────────
            if (w.isOpenToWork) ...[
              _OpenToWorkBadge(),
              SizedBox(height: 20.h),
            ] else
              SizedBox(height: 20.h),

            // ── 2×2 info grid ────────────────────────────────────────
            _InfoGrid(workshot: w),
            SizedBox(height: 24.h),

            // ── View Profile button ──────────────────────────────────
            GradientButton(
              label: 'View Profile',
              onPressed: () => Navigator.of(context).pop(),
            ),

            SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _LargeAvatar extends StatelessWidget {
  const _LargeAvatar({required this.workshot});
  final WorkshotModel workshot;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88.r,
      height: 88.r,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(2.5),
      child: CircleAvatar(
        backgroundColor: WsColors.card,
        backgroundImage: workshot.avatarUrl != null
            ? NetworkImage(workshot.avatarUrl!)
            : null,
        child: workshot.avatarUrl == null
            ? Text(
                workshot.firstInitial,
                style: TextStyle(color: Colors.white, fontSize: 32.sp),
              )
            : null,
      ),
    );
  }
}

class _OpenToWorkBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: WsColors.openToWork.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: WsColors.openToWork.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.r,
            height: 8.r,
            decoration: BoxDecoration(
              color: WsColors.openToWork,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            'Open to work',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: WsColors.openToWork,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.workshot});
  final WorkshotModel workshot;

  @override
  Widget build(BuildContext context) {
    final w = workshot;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _InfoTile(
                icon: Icons.work_outline_rounded,
                label: 'Experience',
                value: w.experienceYears != null
                    ? '${w.experienceYears} year${w.experienceYears == 1 ? '' : 's'}'
                    : '—',
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _InfoTile(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: w.location ?? '—',
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _InfoTile(
                icon: Icons.school_outlined,
                label: 'Education',
                value: w.education ?? '—',
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _InfoTile(
                icon: Icons.person_outline_rounded,
                label: 'Age',
                value: w.age != null ? '${w.age} years' : '—',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: WsColors.card,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: WsColors.textSecondary, size: 18.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10.sp,
                    color: WsColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: WsColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
