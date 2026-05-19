import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';
import '../../data/models/search_models.dart';
import '../../search_colors.dart';

/// Talent result card matching the Figma Search-2 design.
///
/// Shows avatar, name, follow badge, availability badge,
/// role + experience, and location.
class TalentResultCard extends StatefulWidget {
  const TalentResultCard({
    super.key,
    required this.talent,
  });

  final SearchTalentModel talent;

  @override
  State<TalentResultCard> createState() => _TalentResultCardState();
}

class _TalentResultCardState extends State<TalentResultCard> {
  late bool _isFollowing;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.talent.isFollowing;
  }

  @override
  Widget build(BuildContext context) {
    final sc = SearchColors.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/profile/${widget.talent.id}'),
      child: Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: sc.card,
        border: Border.all(color: sc.border),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Avatar ──────────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.network(
              widget.talent.avatarUrl,
              width: 54.r,
              height: 54.r,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 54.r,
                height: 54.r,
                decoration: BoxDecoration(
                  color: AppColors.gradientMid.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Text(
                    widget.talent.fullName[0].toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 20.sp,
                      color: AppColors.gradientMid,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),

          // ── Info column ─────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name row + badges
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.talent.fullName,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: sc.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Follow / Unfollow badge
                    _FollowBadge(
                      isFollowing: _isFollowing,
                      sc: sc,
                      onTap: () => setState(() => _isFollowing = !_isFollowing),
                    ),
                    SizedBox(width: 6.w),
                    // Availability badge
                    if (widget.talent.isAvailableToHire)
                      _AvailableBadge(sc: sc),
                  ],
                ),
                SizedBox(height: 6.h),

                // Role + experience
                Row(
                  children: [
                    Icon(
                      Icons.work_outline_rounded,
                      size: 12.r,
                      color: sc.textSecondary,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${widget.talent.role}  +${widget.talent.experienceYears} Years',
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color: sc.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),

                // Location
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12.r,
                      color: sc.textSecondary,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      widget.talent.location,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color: sc.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

// ── Follow badge ──────────────────────────────────────────────────────────────

class _FollowBadge extends StatelessWidget {
  const _FollowBadge({
    required this.isFollowing,
    required this.sc,
    required this.onTap,
  });

  final bool isFollowing;
  final SearchColors sc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (isFollowing) {
      return GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: Icon(
                Icons.check_circle_rounded,
                size: 13.r,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 3.w),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: Text(
                'Followed',
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add_circle_outline_rounded,
            size: 13.r,
            color: sc.textSecondary,
          ),
          SizedBox(width: 3.w),
          Text(
            'Follow',
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: sc.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Available to hire badge ───────────────────────────────────────────────────

class _AvailableBadge extends StatelessWidget {
  const _AvailableBadge({required this.sc});
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: const Color(0xFF12B76A).withValues(alpha: sc.isDark ? 0.15 : 0.1),
        border: Border.all(
          color: const Color(0xFF12B76A).withValues(alpha: 0.4),
        ),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.r,
            height: 5.r,
            decoration: const BoxDecoration(
              color: Color(0xFF12B76A),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            'Available to hire',
            style: GoogleFonts.poppins(
              fontSize: 9.sp,
              color: const Color(0xFF12B76A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
