import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';
import '../../../workshots/presentation/widgets/gradient_bottom_navbar.dart';
import '../../data/models/profile_models.dart';
import '../bloc/profile_bloc.dart';
import '../profile_colors.dart';
import '../widgets/about_tab.dart';
import '../widgets/information_tab.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_stats_row.dart';
import '../widgets/profile_tab_bar.dart';
import '../widgets/workshots_grid_tab.dart';

/// My Profile screen — own-profile variant of the profile view.
/// Shows Edit + Settings buttons instead of Follow/Chat/Call.
/// Includes the app's bottom nav bar.
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfileBloc()..add(const ProfileMyProfileLoadRequested()),
      child: const _MyProfileBody(),
    );
  }
}

class _MyProfileBody extends StatefulWidget {
  const _MyProfileBody();

  @override
  State<_MyProfileBody> createState() => _MyProfileBodyState();
}

class _MyProfileBodyState extends State<_MyProfileBody> {
  int _navIndex = 4; // Profile tab is active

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
              return const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation(AppColors.gradientMid),
                  strokeWidth: 2.5,
                ),
              );
            }
            if (state is ProfileError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        size: 48.r, color: AppColors.error),
                    SizedBox(height: 12.h),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 13.sp, color: pc.textSecondary),
                    ),
                    SizedBox(height: 16.h),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context
                          .read<ProfileBloc>()
                          .add(const ProfileMyProfileLoadRequested()),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 12.h),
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
              );
            }
            if (state is ProfileLoaded) {
              return _MyProfileContent(
                state: state,
                navIndex: _navIndex,
                onNavTap: _onNavTap,
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _onNavTap(int i) {
    if (i == 0) {
      context.go(AppRoutes.employeeHome);
    } else if (i == 2) {
      context.push(AppRoutes.pickVideo);
    } else if (i == 1) {
      // Chat
    } else if (i == 3) {
      context.push(AppRoutes.interviews);
    } else {
      setState(() => _navIndex = i);
    }
  }
}

// ── My Profile content ────────────────────────────────────────────────────────

class _MyProfileContent extends StatelessWidget {
  const _MyProfileContent({
    required this.state,
    required this.navIndex,
    required this.onNavTap,
  });

  final ProfileLoaded state;
  final int navIndex;
  final void Function(int) onNavTap;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);
    final profile = state.profile;

    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // ── Header ──────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _MyProfileHeader(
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
                        children: [
                          ...previous,
                          if (current != null) current,
                        ],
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

        // ── Bottom nav bar ────────────────────────────────────────────
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: GradientBottomNavbar(
            selectedIndex: navIndex,
            onTap: onNavTap,
          ),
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
          isOwnProfile: true,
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

// ── My Profile header ─────────────────────────────────────────────────────────

class _MyProfileHeader extends StatelessWidget {
  const _MyProfileHeader({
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
      padding: EdgeInsets.fromLTRB(
          16.w, MediaQuery.paddingOf(context).top + 16.h, 16.w, 0),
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
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),

          // ── Location ───────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on_outlined,
                  size: 13.r, color: pc.textSecondary),
              SizedBox(width: 3.w),
              Text(
                profile.location,
                style: GoogleFonts.poppins(
                    fontSize: 12.sp, color: pc.textSecondary),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // ── Status badge ───────────────────────────────────────────
          _StatusBadge(label: profile.statusLabel),
          SizedBox(height: 16.h),

          // ── Edit + Settings row ─────────────────────────────────────
          Row(
            children: [
              // Edit button (fills most of the row)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      context.push(AppRoutes.editProfile),
                  child: Container(
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: pc.isDark ? pc.card : Colors.white,
                      borderRadius: BorderRadius.circular(50.r),
                      border: Border.all(color: pc.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Edit',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: pc.textPrimary,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(
                          Icons.edit_outlined,
                          size: 16.r,
                          color: pc.textPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // Settings icon button
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push(AppRoutes.settings),
                child: Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pc.isDark ? pc.card : Colors.white,
                    border: Border.all(color: pc.border),
                  ),
                  child: Icon(
                    Icons.settings_outlined,
                    size: 18.r,
                    color: pc.textSecondary,
                  ),
                ),
              ),
            ],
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

// ── Status badge ──────────────────────────────────────────────────────────────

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
