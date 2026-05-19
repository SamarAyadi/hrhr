import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../models/workshot_model.dart';
import '../ws_colors.dart';

/// Bottom-left overlay on a WorkShot card showing:
///   • Profile avatar (with "+" badge + gradient border)
///   • Name + Follow button
///   • Headline / job title
///   • Expandable description + "See more" / "See less"
///   • Progress bar area is handled by the parent card
///
/// Tapping the avatar or the chevron opens the profile preview sheet.
class BottomProfileOverlay extends StatefulWidget {
  const BottomProfileOverlay({
    super.key,
    required this.workshot,
    required this.onProfileTap,
    required this.onFollowTap,
  });

  final WorkshotModel workshot;
  final VoidCallback onProfileTap;
  final VoidCallback onFollowTap;

  @override
  State<BottomProfileOverlay> createState() => _BottomProfileOverlayState();
}

class _BottomProfileOverlayState extends State<BottomProfileOverlay> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final w = widget.workshot;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Chevron (pull-up affordance) ──────────────────────────
          GestureDetector(
            onTap: widget.onProfileTap,
            child: Center(
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                color: Colors.white.withValues(alpha: 0.7),
                size: 26.r,
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // ── Avatar + name row ──────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with gradient border + "+" badge
              GestureDetector(
                onTap: widget.onProfileTap,
                child: _AvatarWithBadge(workshot: w),
              ),
              SizedBox(width: 10.w),

              // Name + follow button
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: widget.onProfileTap,
                        behavior: HitTestBehavior.opaque,
                        child: Text(
                          w.fullName,
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    _FollowButton(
                      isFollowing: w.isFollowing,
                      onTap: widget.onFollowTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          // ── Headline ───────────────────────────────────────────────
          Text(
            w.headline,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 4.h),

          // ── Expandable description ─────────────────────────────────
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: _DescriptionCollapsed(
              text: w.description,
              onSeeMore: () => setState(() => _expanded = true),
            ),
            secondChild: _DescriptionExpanded(
              text: w.description,
              onSeeLess: () => setState(() => _expanded = false),
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({required this.workshot});
  final WorkshotModel workshot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52.r,
      height: 52.r,
      child: Stack(
        children: [
          // Gradient border ring
          Container(
            width: 52.r,
            height: 52.r,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(2),
            child: CircleAvatar(
              backgroundColor: WsColors.card,
              backgroundImage: workshot.avatarUrl != null
                  ? NetworkImage(workshot.avatarUrl!)
                  : null,
              child: workshot.avatarUrl == null
                  ? Text(
                      workshot.firstInitial,
                      style: TextStyle(color: Colors.white, fontSize: 18.sp),
                    )
                  : null,
            ),
          ),
          // "+" badge
          Positioned(
            bottom: 0,
            left: 0,
            child: Container(
              width: 18.r,
              height: 18.r,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: Colors.white, size: 12.r),
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.isFollowing, required this.onTap});
  final bool isFollowing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isFollowing
              ? Colors.white.withValues(alpha: 0.15)
              : Colors.transparent,
          border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFollowing ? Icons.check : Icons.person_add_outlined,
              color: Colors.white,
              size: 14.r,
            ),
            SizedBox(width: 4.w),
            Text(
              isFollowing ? 'Following' : 'Follow',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DescriptionCollapsed extends StatelessWidget {
  const _DescriptionCollapsed({required this.text, required this.onSeeMore});
  final String text;
  final VoidCallback onSeeMore;

  @override
  Widget build(BuildContext context) {
    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        children: [
          TextSpan(
            text: text,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
          WidgetSpan(
            child: GestureDetector(
              onTap: onSeeMore,
              child: Text(
                ' See more',
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionExpanded extends StatelessWidget {
  const _DescriptionExpanded({required this.text, required this.onSeeLess});
  final String text;
  final VoidCallback onSeeLess;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.white.withValues(alpha: 0.8),
            height: 1.5,
          ),
        ),
        GestureDetector(
          onTap: onSeeLess,
          child: Text(
            ' See less',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
