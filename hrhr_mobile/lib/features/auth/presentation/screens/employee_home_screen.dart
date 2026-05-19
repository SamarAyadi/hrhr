import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../routes/app_router.dart';
import '../../../employee_profile/data/models/employee_profile_model.dart';
import '../../../employee_profile/data/repositories/employee_profile_repository_impl.dart';
import '../bloc/auth_bloc.dart';

/// Employee Home placeholder screen — Phase 3 / 4 scaffold.
///
/// Shows:
///   • Authenticated user's avatar initials, name, role badge
///   • Employee profile: headline, location, skills chips
///   • Logout → clears session → /login
///
/// On init:
///   • Dispatches [GetCurrentUserRequested] if session is not yet verified.
///   • Fetches employee profile via GET /employees/me/profile.
///
/// On [AuthUnauthenticated] → redirects to /login.
class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  EmployeeProfileModel? _profile;
  bool _loadingProfile = false;

  @override
  void initState() {
    super.initState();
    // Verify the stored token is still valid
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      context.read<AuthBloc>().add(const GetCurrentUserRequested());
    }
    // Fetch profile data in parallel (non-blocking)
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() => _loadingProfile = true);
    try {
      final profile =
          await EmployeeProfileRepositoryImpl().getMyProfile();
      if (mounted) setState(() => _profile = profile);
    } catch (_) {
      // Profile fetch is non-critical — auth session is unaffected.
      // The user can still use the app; the profile section just stays empty.
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  void _onLogout() {
    context.read<AuthBloc>().add(const LogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          context.go(AppRoutes.login);
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              // ── Loading / verifying session ─────────────────────────
              if (state is AuthInitial || state is AuthLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.gradientMid,
                  ),
                );
              }

              final user =
                  state is AuthAuthenticated ? state : null;

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Avatar + name ───────────────────────────────
                    Center(
                      child: Column(
                        children: [
                          _AvatarCircle(name: user?.fullName ?? ''),
                          SizedBox(height: AppSpacing.md),
                          Text(
                            user?.fullName ?? '',
                            style: AppTypography.h2,
                            textAlign: TextAlign.center,
                          ),
                          if (user?.email != null) ...[
                            SizedBox(height: AppSpacing.xs),
                            Text(
                              user!.email!,
                              style: AppTypography.bodyMd
                                  .copyWith(color: AppColors.hintText),
                            ),
                          ],
                          SizedBox(height: AppSpacing.sm),
                          _RoleBadge(role: user?.role ?? ''),
                        ],
                      ),
                    ),

                    SizedBox(height: AppSpacing.xl),

                    // ── Profile card ────────────────────────────────
                    _ProfileCard(
                      profile: _profile,
                      loading: _loadingProfile,
                    ),

                    SizedBox(height: AppSpacing.xl),

                    // ── Info banner ─────────────────────────────────
                    _InfoBanner(),

                    SizedBox(height: AppSpacing.xl),

                    // ── Logout button ───────────────────────────────
                    GradientButton(
                      label: 'Logout',
                      onPressed: _onLogout,
                      isLoading: state is AuthLoading,
                    ),

                    SizedBox(height: AppSpacing.md),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.isEmpty || fullName.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  // Make accessible to _AvatarCircle below
  String initialsFor(String name) => _initials(name);
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.name});
  final String name;

  String _initials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.isEmpty || fullName.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80.r,
      height: 80.r,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
      ),
      child: Center(
        child: Text(
          _initials(name),
          style: AppTypography.h2.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});
  final String role;

  @override
  Widget build(BuildContext context) {
    if (role.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        gradient: AppColors.softToggleGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        role.toUpperCase(),
        style: AppTypography.labelSm.copyWith(
          color: AppColors.gradientMid,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Profile card — shows headline, location, experience, skills.
/// Shows a loading shimmer while the profile fetch is in flight.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.loading,
  });
  final EmployeeProfileModel? profile;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: loading
          ? _ProfileSkeleton()
          : _ProfileContent(profile: profile),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonLine(width: 140.w),
        SizedBox(height: AppSpacing.sm),
        _SkeletonLine(width: 100.w),
        SizedBox(height: AppSpacing.md),
        Row(children: [
          _SkeletonLine(width: 60.w, height: 28.h),
          SizedBox(width: 8.w),
          _SkeletonLine(width: 70.w, height: 28.h),
          SizedBox(width: 8.w),
          _SkeletonLine(width: 50.w, height: 28.h),
        ]),
      ],
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.width, this.height = 16});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height.h,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.profile});
  final EmployeeProfileModel? profile;

  @override
  Widget build(BuildContext context) {
    final p = profile;

    // No profile data yet — show a friendly empty state
    if (p == null || !p.hasAnyProfile) {
      return Row(
        children: [
          Icon(Icons.person_outline_rounded,
              color: AppColors.hintText, size: 20.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Your profile is empty. Complete it to stand out to employers.',
              style: AppTypography.bodyMd
                  .copyWith(color: AppColors.hintText),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Headline ──────────────────────────────────────────────────
        if (p.headline != null && p.headline!.isNotEmpty) ...[
          Row(
            children: [
              Icon(Icons.work_outline_rounded,
                  color: AppColors.gradientMid, size: 18.r),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  p.headline!,
                  style: AppTypography.labelLg
                      .copyWith(color: AppColors.heading),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
        ],

        // ── Location ──────────────────────────────────────────────────
        if (p.location != null && p.location!.isNotEmpty) ...[
          Row(
            children: [
              Icon(Icons.location_on_outlined,
                  color: AppColors.hintText, size: 16.r),
              SizedBox(width: 4.w),
              Text(
                p.location!,
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.hintText),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
        ],

        // ── Experience ────────────────────────────────────────────────
        if (p.experience != null && p.experience!.isNotEmpty) ...[
          Row(
            children: [
              Icon(Icons.history_edu_outlined,
                  color: AppColors.hintText, size: 16.r),
              SizedBox(width: 4.w),
              Text(
                p.experience!,
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.hintText),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
        ],

        // ── Skills ────────────────────────────────────────────────────
        if (p.skills.isNotEmpty) ...[
          SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: p.skills
                .take(10) // cap at 10 for display
                .map((skill) => _SkillChip(skill: skill))
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.skill});
  final String skill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        gradient: AppColors.softToggleGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(
          color: AppColors.gradientMid.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        skill,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.gradientMid,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded,
              color: AppColors.gradientMid, size: 20.r),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Phase 4 placeholder — full home feed, video upload, '
              'and job browsing arrive in Phase 5+.',
              style: AppTypography.bodyMd
                  .copyWith(color: AppColors.hintText),
            ),
          ),
        ],
      ),
    );
  }
}
