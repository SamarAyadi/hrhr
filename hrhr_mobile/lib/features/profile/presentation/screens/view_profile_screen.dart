import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../interviews/presentation/widgets/request_interview_sheet.dart';
import '../../data/models/profile_models.dart';
import '../bloc/profile_bloc.dart';
import '../profile_colors.dart';
import '../widgets/about_tab.dart';
import '../widgets/information_tab.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_stats_row.dart';
import '../widgets/profile_tab_bar.dart';
import '../widgets/workshots_grid_tab.dart';

/// Public profile screen — shown when tapping a talent card or workshot avatar.
///
/// Shows the full profile for [userId] with Follow/Chat/Call action row.
/// If [isOwnProfile] is true, this renders the "My Profile" variant instead
/// (use [MyProfileScreen] for the canonical own-profile route).
class ViewProfileScreen extends StatelessWidget {
  const ViewProfileScreen({
    super.key,
    required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfileBloc()..add(ProfileLoadRequested(userId, isOwnProfile: false)),
      child: _ViewProfileBody(userId: userId),
    );
  }
}

class _ViewProfileBody extends StatelessWidget {
  const _ViewProfileBody({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: pc.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: pc.bg,
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const _LoadingView();
            }
            if (state is ProfileError) {
              return _ErrorView(
                message: state.message,
                onRetry: () => context
                    .read<ProfileBloc>()
                    .add(ProfileLoadRequested(userId, isOwnProfile: false)),
              );
            }
            if (state is ProfileLoaded) {
              return _ProfileContent(state: state, userId: userId);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ── Main content ──────────────────────────────────────────────────────────────

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.state, required this.userId});

  final ProfileLoaded state;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);
    final profile = state.profile;
    final isCompany = profile.type == ProfileType.company;

    return Stack(
      children: [
        // ── Scrollable body ───────────────────────────────────────────
        Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // ── Header ──────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _ProfileHeader(
                      profile: profile,
                      pc: pc,
                      state: state,
                    ),
                  ),

                  // ── Tab bar (sticky) ─────────────────────────────────
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      activeIndex: state.activeTab,
                      onTabChanged: (i) => context
                          .read<ProfileBloc>()
                          .add(ProfileTabChanged(i)),
                      pc: pc,
                    ),
                  ),

                  // ── Tab content ──────────────────────────────────────
                  SliverFillRemaining(
                    hasScrollBody: true,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      layoutBuilder: (current, previous) => Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.topCenter,
                        children: [...previous, if (current != null) current],
                      ),
                      child: _tabContent(
                        key: ValueKey(state.activeTab),
                        state: state,
                        context: context,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // ── Fixed bottom CTA — show on employee profiles only ─────────
        if (!isCompany)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _RequestInterviewButton(
              pc: pc,
              profile: profile,
              userId: userId,
            ),
          ),

        // ── Back button ───────────────────────────────────────────────
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8.h,
          left: 12.w,
          child: _BackButton(pc: pc),
        ),
      ],
    );
  }

  Widget _tabContent({
    required ValueKey key,
    required ProfileLoaded state,
    required BuildContext context,
  }) {
    switch (state.activeTab) {
      case 1:
        return WorkshotsGridTab(
          key: key,
          workshots: state.profile.workshots,
        );
      case 2:
        return InformationTab(
          key: key,
          profile: state.profile,
          isOwnProfile: state.isOwnProfile,
          onExperienceAdded: (exp) =>
              context.read<ProfileBloc>().add(ProfileExperienceAdded(exp)),
          onEducationAdded: (edu) =>
              context.read<ProfileBloc>().add(ProfileEducationAdded(edu)),
          onSkillAdded: (sk) =>
              context.read<ProfileBloc>().add(ProfileSkillAdded(sk)),
        );
      default:
        return AboutTab(key: key, profile: state.profile);
    }
  }
}

// ── Profile header ────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.pc,
    required this.state,
  });

  final ProfileModel profile;
  final ProfileColors pc;
  final ProfileLoaded state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, MediaQuery.paddingOf(context).top + 52.h, 16.w, 0),
      child: Column(
        children: [
          // ── Avatar ─────────────────────────────────────────────────
          ProfileAvatar(
            avatarUrl: profile.avatarUrl,
            fullName: profile.fullName,
            size: 110.r,
          ),
          SizedBox(height: 14.h),

          // ── Name ───────────────────────────────────────────────────
          Text(
            profile.fullName,
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: pc.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),

          // ── Role ───────────────────────────────────────────────────
          Text(
            profile.role,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: pc.textSecondary,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),

          // ── Location ───────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 13.r,
                color: pc.textSecondary,
              ),
              SizedBox(width: 3.w),
              Text(
                profile.location,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: pc.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // ── Status badge ───────────────────────────────────────────
          _StatusBadge(label: profile.statusLabel),
          SizedBox(height: 16.h),

          // ── Action row: Chat | Follow | Call ───────────────────────
          _ViewActionRow(
            profile: profile,
            pc: pc,
            onFollowTap: () =>
                context.read<ProfileBloc>().add(const ProfileFollowToggled()),
          ),
          SizedBox(height: 20.h),

          // ── Stats ──────────────────────────────────────────────────
          ProfileStatsRow(
            stat1: profile.stat1,
            stat2: profile.stat2,
            stat3: profile.stat3,
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

// ── Action row for View Profile ───────────────────────────────────────────────

class _ViewActionRow extends StatelessWidget {
  const _ViewActionRow({
    required this.profile,
    required this.pc,
    required this.onFollowTap,
  });

  final ProfileModel profile;
  final ProfileColors pc;
  final VoidCallback onFollowTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Chat icon
        _IconCircleButton(
          icon: Icons.chat_bubble_outline_rounded,
          pc: pc,
          onTap: () {},
        ),
        SizedBox(width: 12.w),

        // Follow / Following pill button
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onFollowTap,
          child: Container(
            height: 44.h,
            width: 180.w,
            decoration: BoxDecoration(
              color: pc.isDark ? pc.card : Colors.white,
              borderRadius: BorderRadius.circular(50.r),
              border: Border.all(color: pc.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  profile.isFollowing
                      ? Icons.person_rounded
                      : Icons.person_add_outlined,
                  size: 16.r,
                  color: profile.isFollowing
                      ? AppColors.gradientMid
                      : pc.textPrimary,
                ),
                SizedBox(width: 6.w),
                Text(
                  profile.isFollowing ? 'Following' : 'Follow',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: profile.isFollowing
                        ? AppColors.gradientMid
                        : pc.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 12.w),

        // Call icon
        _IconCircleButton(
          icon: Icons.phone_outlined,
          pc: pc,
          onTap: () {},
        ),
      ],
    );
  }
}

// ── Reusable sub-widgets ──────────────────────────────────────────────────────

class _IconCircleButton extends StatelessWidget {
  const _IconCircleButton({
    required this.icon,
    required this.pc,
    required this.onTap,
  });

  final IconData icon;
  final ProfileColors pc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pc.isDark ? pc.card : Colors.white,
          border: Border.all(color: pc.border),
        ),
        child: Icon(icon, size: 18.r, color: pc.textSecondary),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.4),
        ),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestInterviewButton extends StatelessWidget {
  const _RequestInterviewButton({
    required this.pc,
    required this.profile,
    required this.userId,
  });

  final ProfileColors pc;
  final ProfileModel profile;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: pc.bg,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, bottom + 12.h),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showRequestInterviewSheet(
          context,
          candidateId: userId,
          candidateName: profile.fullName,
          candidateAvatarUrl: profile.avatarUrl,
          candidateRole: profile.role,
        ),
        child: Container(
          height: 52.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(50.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: Colors.white,
                size: 18.r,
              ),
              SizedBox(width: 8.w),
              Text(
                'Request Interview',
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.pc});

  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pc.isDark
              ? Colors.white10
              : Colors.white.withValues(alpha: 0.85),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16.r,
          color: pc.textPrimary,
        ),
      ),
    );
  }
}

// ── Sticky tab bar delegate ───────────────────────────────────────────────────

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarDelegate({
    required this.activeIndex,
    required this.onTabChanged,
    required this.pc,
  });

  final int activeIndex;
  final void Function(int) onTabChanged;
  final ProfileColors pc;

  @override
  double get minExtent => 62.h;

  @override
  double get maxExtent => 62.h;

  @override
  bool shouldRebuild(_TabBarDelegate old) =>
      old.activeIndex != activeIndex || old.pc != pc;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: pc.bg,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: ProfileTabBar(
        activeIndex: activeIndex,
        onTabChanged: onTabChanged,
      ),
    );
  }
}

// ── Loading / Error states ────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation(AppColors.gradientMid),
        strokeWidth: 2.5,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48.r,
              color: AppColors.error,
            ),
            SizedBox(height: 12.h),
            Text(
              'Failed to load profile',
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: pc.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: pc.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRetry,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: AppColors.gradientMid,
                    fontWeight: FontWeight.w600,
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
