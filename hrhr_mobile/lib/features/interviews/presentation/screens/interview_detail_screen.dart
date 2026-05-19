import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_router.dart';
import '../../data/models/interview_model.dart';
import '../cubit/interviews_cubit.dart';
import '../cubit/interviews_state.dart';
import '../widgets/company_logo_widget.dart';
import '../widgets/reason_sheet.dart';
import '../widgets/schedule_info_tile.dart';
import '../widgets/status_badge.dart';
import '../widgets/success_modal.dart';

class InterviewDetailScreen extends StatelessWidget {
  const InterviewDetailScreen({super.key, required this.interviewId});

  final String interviewId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InterviewsCubit, InterviewsState>(
      builder: (context, state) {
        if (state is! InterviewsLoaded) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(AppColors.gradientMid),
                strokeWidth: 2.5,
              ),
            ),
          );
        }

        final interview = state.findById(interviewId);
        if (interview == null) {
          return Scaffold(
            body: Center(
              child: Text(
                'Interview not found',
                style: GoogleFonts.poppins(fontSize: 14.sp),
              ),
            ),
          );
        }

        return _DetailBody(interview: interview);
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.interview});
  final InterviewModel interview;

  Future<void> _accept(BuildContext context) async {
    final cubit = context.read<InterviewsCubit>();
    await cubit.accept(interview.id);
    if (!context.mounted) return;
    await showAcceptSuccessModal(
      context,
      onGoToUpcoming: () {
        cubit.switchTab(1);
        Navigator.of(context).maybePop();
      },
    );
  }

  Future<void> _decline(BuildContext context) async {
    final reason = await showReasonSheet(
      context,
      title: 'Rejected',
      reasonLabel: 'Rejection Reason',
      hint: 'Please provide a reason for rejection...',
    );
    if (reason == null || !context.mounted) return;
    context.read<InterviewsCubit>().decline(interview.id, reason);
    Navigator.of(context).maybePop();
  }

  void _reschedule(BuildContext context) {
    final cubit = context.read<InterviewsCubit>();
    context.push(
      '${AppRoutes.rescheduleInterview}/${interview.id}',
      extra: cubit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: cs.surface,
        body: CustomScrollView(
          slivers: [
            // ── App bar ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, top + 14.h, 16.w, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 42.r,
                        height: 42.r,
                        decoration: BoxDecoration(
                          color: cs.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                            )
                          ],
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16.r,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Text(
                      'Interview',
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Company hero ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 24.h),
                child: Center(
                  child: Column(
                    children: [
                      CompanyLogoWidget(
                        companyId: interview.companyId,
                        companyName: interview.companyName,
                        size: 90,
                        borderRadius: 22,
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        interview.companyName,
                        style: GoogleFonts.poppins(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        interview.companySubtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      StatusBadge(status: interview.status),
                      SizedBox(height: 20.h),

                      // Stats row
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _Stat(
                              value: interview.rating.toStringAsFixed(1),
                              label: 'Rating',
                            ),
                            _VertDivider(),
                            _Stat(
                              value: interview.employeesCount,
                              label: 'Employees',
                            ),
                            _VertDivider(),
                            _Stat(
                              value: interview.positionsCount,
                              label: 'Positions',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Status-specific content ───────────────────────────────────
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  16.w, 24.h, 16.w, bottom + 16.h),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  _buildContent(context),
                ),
              ),
            ),
          ],
        ),

        // ── Fixed bottom CTA ─────────────────────────────────────────────
        bottomNavigationBar: _buildBottomBar(context, bottom),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    switch (interview.status) {
      case InterviewStatus.pending:
        return [_ScheduleCard(interview: interview)];
      case InterviewStatus.upcoming:
        return [
          _PositionCard(interview: interview),
          SizedBox(height: 12.h),
          _ScheduleCard(interview: interview),
        ];
      case InterviewStatus.canceled:
        return [
          _PositionCard(interview: interview),
          SizedBox(height: 12.h),
          _InfoCard(
            icon: Icons.cancel_outlined,
            iconColor: AppColors.error,
            iconBg: AppColors.error.withValues(alpha: 0.1),
            title: 'Cancel Reason',
            body: interview.cancelReason ?? 'No reason provided.',
          ),
        ];
      case InterviewStatus.rejected:
        return [
          _PositionCard(interview: interview),
          SizedBox(height: 12.h),
          if (interview.feedback != null) ...[
            _InfoCard(
              icon: Icons.info_outline_rounded,
              iconColor: const Color(0xFF5A8FE0),
              iconBg: const Color(0xFFE8F0FF),
              title: 'Feedback',
              body: interview.feedback!,
            ),
            SizedBox(height: 12.h),
          ],
          _InfoCard(
            icon: Icons.cancel_outlined,
            iconColor: AppColors.error,
            iconBg: AppColors.error.withValues(alpha: 0.1),
            title: 'Rejection Reason',
            body: interview.rejectionReason ?? 'No reason provided.',
          ),
        ];
      case InterviewStatus.completed:
        return [
          _PositionCard(interview: interview),
          SizedBox(height: 12.h),
          _ScheduleCard(interview: interview),
        ];
    }
  }

  Widget? _buildBottomBar(BuildContext context, double bottom) {
    switch (interview.status) {
      case InterviewStatus.pending:
        return _PendingBar(
          onAccept: () => _accept(context),
          onDecline: () => _decline(context),
          onReschedule: () => _reschedule(context),
          bottom: bottom,
        );
      case InterviewStatus.upcoming:
        return _SingleGradientBar(
          label: 'Join Meeting',
          onTap: () {},
          bottom: bottom,
        );
      case InterviewStatus.canceled:
        return _SingleGradientBar(
          label: 'Reschedule',
          onTap: () => _reschedule(context),
          bottom: bottom,
        );
      case InterviewStatus.rejected:
      case InterviewStatus.completed:
        return null;
    }
  }
}

// ── Stat widget ───────────────────────────────────────────────────────────────

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.sp,
            color: const Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36.h,
      width: 1,
      color: Theme.of(context).colorScheme.outline,
    );
  }
}

// ── Schedule card ─────────────────────────────────────────────────────────────

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.interview});
  final InterviewModel interview;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4.w,
                height: 18.h,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                'Interview Schedule',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ScheduleInfoTile(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: interview.formattedDate,
            iconBg: const Color(0xFFEEEBF6),
            iconColor: AppColors.gradientMid,
          ),
          SizedBox(height: 12.h),
          ScheduleInfoTile(
            icon: Icons.access_time_rounded,
            label: 'Time',
            value: interview.timeDisplay,
            iconBg: const Color(0xFFEEEBF6),
            iconColor: AppColors.gradientMid,
          ),
          SizedBox(height: 12.h),
          ScheduleInfoTile(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: interview.location,
            iconBg: const Color(0xFFEEF0FF),
            iconColor: AppColors.gradientMid,
          ),
          if (interview.meetingType.isNotEmpty) ...[
            SizedBox(height: 12.h),
            ScheduleInfoTile(
              icon: Icons.video_call_outlined,
              label: 'Meeting Type',
              value: interview.meetingType,
              iconBg: const Color(0xFFEEF0FF),
              iconColor: const Color(0xFF5A8FE0),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Position card ─────────────────────────────────────────────────────────────

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.interview});
  final InterviewModel interview;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: const Color(0xFFEEEBF6),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.badge_outlined,
              size: 22.r,
              color: AppColors.gradientMid,
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Applied Position',
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                interview.position,
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${interview.employmentType} • ${interview.workType} • ${interview.seniority}',
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Generic info card (Feedback / Rejection Reason / Cancel Reason) ──────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17.r, color: iconColor),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  body,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: const Color(0xFF6B7280),
                    height: 1.5,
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

// ── Bottom bars ───────────────────────────────────────────────────────────────

class _PendingBar extends StatelessWidget {
  const _PendingBar({
    required this.onAccept,
    required this.onDecline,
    required this.onReschedule,
    required this.bottom,
  });

  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onReschedule;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surface,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, bottom + 12.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Accept (full width gradient)
          GestureDetector(
            onTap: onAccept,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: double.infinity,
              height: 52.h,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(50.r),
              ),
              alignment: Alignment.center,
              child: Text(
                'Accept Interview',
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onDecline,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 46.h,
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(50.r),
                      border: Border.all(color: cs.outline),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Decline',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gradientMid,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: GestureDetector(
                  onTap: onReschedule,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 46.h,
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(50.r),
                      border: Border.all(color: cs.outline),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Reschedule',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gradientMid,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SingleGradientBar extends StatelessWidget {
  const _SingleGradientBar({
    required this.label,
    required this.onTap,
    required this.bottom,
  });

  final String label;
  final VoidCallback onTap;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, bottom + 12.h),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 52.h,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(50.r),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
