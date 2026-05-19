import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../data/models/interview_model.dart';
import 'company_logo_widget.dart';
import 'status_badge.dart';

/// Full interview card — matches Figma for all 5 statuses.
class InterviewCard extends StatelessWidget {
  const InterviewCard({
    super.key,
    required this.interview,
    required this.onCardTap,
    required this.onPrimaryAction,
    required this.onSecondaryAction,
  });

  final InterviewModel interview;
  final VoidCallback onCardTap;

  /// Primary CTA: Accept / Join Meeting / Reschedule / View Details
  final VoidCallback onPrimaryAction;

  /// Secondary CTA: Details — null hides the secondary button
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCardTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(interview: interview),
            _Body(
              interview: interview,
              onPrimaryAction: onPrimaryAction,
              onSecondaryAction: onSecondaryAction,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Card header (gradient section) ───────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.interview});
  final InterviewModel interview;

  static String _shortMonth(int m) {
    const n = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return n[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFECE4FF), Color(0xFFE4ECFF)],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Company logo
          CompanyLogoWidget(
            companyId: interview.companyId,
            companyName: interview.companyName,
            size: 52,
          ),
          SizedBox(width: 12.w),

          // Company name + rating
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  interview.companyName,
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A3E),
                  ),
                ),
                SizedBox(height: 3.h),
                Row(
                  children: [
                    Text(
                      'Rate ${interview.rating.toStringAsFixed(1)}',
                      style: GoogleFonts.poppins(
                        fontSize: 11.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.star_rounded,
                      size: 13.r,
                      color: const Color(0xFFF59F00),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Date badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D5E),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${interview.interviewDate.day}',
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _shortMonth(interview.interviewDate.month),
                  style: GoogleFonts.poppins(
                    fontSize: 9.sp,
                    color: Colors.white70,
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

// ── Card body (white section) ─────────────────────────────────────────────────

class _Body extends StatelessWidget {
  const _Body({
    required this.interview,
    required this.onPrimaryAction,
    required this.onSecondaryAction,
  });

  final InterviewModel interview;
  final VoidCallback onPrimaryAction;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Posted time + status badge
          Row(
            children: [
              Text(
                interview.postedAgo,
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
              const Spacer(),
              StatusBadge(status: interview.status),
            ],
          ),
          SizedBox(height: 10.h),
          Divider(height: 1, color: const Color(0xFFF3F4F6)),
          SizedBox(height: 10.h),

          // Position
          Row(
            children: [
              Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEBF6),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.badge_outlined,
                  size: 17.r,
                  color: AppColors.gradientMid,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Position',
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                    Text(
                      interview.position,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A3E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Divider(height: 1, color: const Color(0xFFF3F4F6)),
          SizedBox(height: 10.h),

          // Time + Location
          Row(
            children: [
              Expanded(
                child: _InfoPair(
                  icon: Icons.access_time_rounded,
                  label: 'Time',
                  value: interview.timeDisplay,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _InfoPair(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  value: interview.location,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Action buttons
          _CardActions(
            interview: interview,
            onPrimaryAction: onPrimaryAction,
            onSecondaryAction: onSecondaryAction,
          ),
        ],
      ),
    );
  }
}

class _InfoPair extends StatelessWidget {
  const _InfoPair({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28.r,
          height: 28.r,
          decoration: BoxDecoration(
            color: const Color(0xFFEEEBF6),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14.r, color: AppColors.gradientMid),
        ),
        SizedBox(width: 7.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10.sp,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A3E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CardActions extends StatelessWidget {
  const _CardActions({
    required this.interview,
    required this.onPrimaryAction,
    required this.onSecondaryAction,
  });

  final InterviewModel interview;
  final VoidCallback onPrimaryAction;
  final VoidCallback? onSecondaryAction;

  String get _primaryLabel {
    switch (interview.status) {
      case InterviewStatus.pending:
        return 'Accept Interview';
      case InterviewStatus.upcoming:
        return 'Join Meeting';
      case InterviewStatus.canceled:
        return 'Reschedule';
      case InterviewStatus.rejected:
        return 'View Details';
      case InterviewStatus.completed:
        return 'View Details';
    }
  }

  bool get _showSecondary =>
      interview.status != InterviewStatus.rejected &&
      interview.status != InterviewStatus.completed;

  bool get _primaryIsGradient =>
      interview.status != InterviewStatus.rejected &&
      interview.status != InterviewStatus.completed;

  @override
  Widget build(BuildContext context) {
    if (!_showSecondary) {
      // Single full-width outlined button
      return GestureDetector(
        onTap: onPrimaryAction,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50.r),
            border: Border.all(color: const Color(0xFFE4E7EC)),
          ),
          alignment: Alignment.center,
          child: Text(
            _primaryLabel,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.gradientMid,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        // Primary gradient button
        Expanded(
          flex: 3,
          child: GestureDetector(
            onTap: onPrimaryAction,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 44.h,
              decoration: BoxDecoration(
                gradient: _primaryIsGradient
                    ? AppColors.primaryGradient
                    : null,
                color: _primaryIsGradient ? null : Colors.white,
                borderRadius: BorderRadius.circular(50.r),
                border: _primaryIsGradient
                    ? null
                    : Border.all(color: const Color(0xFFE4E7EC)),
              ),
              alignment: Alignment.center,
              child: Text(
                _primaryLabel,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: _primaryIsGradient
                      ? Colors.white
                      : AppColors.gradientMid,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),

        // Secondary "Details" outlined button
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: onSecondaryAction,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 44.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.r),
                border: Border.all(color: const Color(0xFFE4E7EC)),
              ),
              alignment: Alignment.center,
              child: Text(
                'Details',
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gradientMid,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
