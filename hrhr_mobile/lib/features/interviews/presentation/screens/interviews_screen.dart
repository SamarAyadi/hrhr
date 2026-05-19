import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_router.dart';
import '../../../workshots/presentation/widgets/gradient_bottom_navbar.dart';
import '../../data/models/interview_model.dart';
import '../cubit/interviews_cubit.dart';
import '../cubit/interviews_state.dart';
import '../widgets/empty_interviews.dart';
import '../widgets/interview_card.dart';
import '../widgets/interview_tabs.dart';
import '../widgets/reason_sheet.dart';
import '../widgets/success_modal.dart';


class InterviewsScreen extends StatefulWidget {
  const InterviewsScreen({super.key});

  @override
  State<InterviewsScreen> createState() => _InterviewsScreenState();
}

class _InterviewsScreenState extends State<InterviewsScreen> {
  int _navIndex = 3;

  void _onNavTap(int i) {
    if (i == 0) {
      context.go(AppRoutes.employeeHome);
    } else if (i == 1) {
      context.push(AppRoutes.chats);
    } else if (i == 2) {
      context.push(AppRoutes.pickVideo);
    } else if (i == 4) {
      context.push(AppRoutes.myProfile);
    } else {
      setState(() => _navIndex = i);
    }
  }

  Future<void> _onAccept(
    BuildContext context,
    InterviewModel interview,
  ) async {
    final cubit = context.read<InterviewsCubit>();
    await cubit.accept(interview.id);
    if (!context.mounted) return;
    await showAcceptSuccessModal(
      context,
      onGoToUpcoming: () => cubit.switchTab(1),
    );
  }

  Future<void> _onDecline(
    BuildContext context,
    InterviewModel interview,
  ) async {
    final reason = await showReasonSheet(
      context,
      title: 'Rejected',
      reasonLabel: 'Rejection Reason',
      hint: 'Please provide a reason for rejection...',
    );
    if (reason == null || !context.mounted) return;
    context.read<InterviewsCubit>().decline(interview.id, reason);
  }

  Future<void> _onCancel(
    BuildContext context,
    InterviewModel interview,
  ) async {
    final reason = await showReasonSheet(
      context,
      title: 'Cancel',
      reasonLabel: 'Cancelation Reason',
      hint: 'Please provide a reason for Cancelation...',
    );
    if (reason == null || !context.mounted) return;
    context.read<InterviewsCubit>().cancel(interview.id, reason);
  }

  void _pushDetail(BuildContext context, InterviewModel interview) {
    final cubit = context.read<InterviewsCubit>();
    context.push(
      '${AppRoutes.interviewDetail}/${interview.id}',
      extra: cubit,
    );
  }

  VoidCallback _primaryAction(BuildContext ctx, InterviewModel iv) {
    switch (iv.status) {
      case InterviewStatus.pending:
        return () => _onAccept(ctx, iv);
      case InterviewStatus.upcoming:
        return () => _pushDetail(ctx, iv);
      case InterviewStatus.canceled:
        return () {
          final cubit = ctx.read<InterviewsCubit>();
          ctx.push(
            '${AppRoutes.rescheduleInterview}/${iv.id}',
            extra: cubit,
          );
        };
      case InterviewStatus.rejected:
      case InterviewStatus.completed:
        return () => _pushDetail(ctx, iv);
    }
  }

  VoidCallback? _secondaryAction(BuildContext ctx, InterviewModel iv) {
    switch (iv.status) {
      case InterviewStatus.pending:
        return () => _pushDetail(ctx, iv);
      case InterviewStatus.upcoming:
        return () => _pushDetail(ctx, iv);
      case InterviewStatus.canceled:
        return () => _pushDetail(ctx, iv);
      case InterviewStatus.rejected:
      case InterviewStatus.completed:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: BlocBuilder<InterviewsCubit, InterviewsState>(
          builder: (context, state) {
            return Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          // ── App bar ──────────────────────────────────
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                20.w,
                                MediaQuery.paddingOf(context).top + 20.h,
                                20.w,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Interviews',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    state is InterviewsLoaded
                                        ? 'You have ${state.pendingCount} Pending Interview${state.pendingCount == 1 ? '' : 's'}'
                                        : 'Loading interviews…',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.sp,
                                      color: const Color(0xFF6B7280),
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                ],
                              ),
                            ),
                          ),

                          // ── Tab bar ──────────────────────────────────
                          if (state is InterviewsLoaded)
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _TabDelegate(
                                activeIndex: state.activeTab,
                                onTabChanged: (i) =>
                                    context
                                        .read<InterviewsCubit>()
                                        .switchTab(i),
                                bg: Theme.of(context).colorScheme.surface,
                              ),
                            ),

                          // ── Content ───────────────────────────────────
                          if (state is InterviewsLoading)
                            const SliverFillRemaining(
                              child: Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation(
                                      AppColors.gradientMid),
                                  strokeWidth: 2.5,
                                ),
                              ),
                            )
                          else if (state is InterviewsError)
                            SliverFillRemaining(
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.error_outline_rounded,
                                        size: 48.r, color: AppColors.error),
                                    SizedBox(height: 12.h),
                                    Text(state.message,
                                        style: GoogleFonts.poppins(
                                            fontSize: 13.sp,
                                            color: const Color(0xFF6B7280))),
                                    SizedBox(height: 16.h),
                                    GestureDetector(
                                      onTap: () => context
                                          .read<InterviewsCubit>()
                                          .load(),
                                      child: Text('Retry',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14.sp,
                                            color: AppColors.gradientMid,
                                            fontWeight: FontWeight.w600,
                                          )),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (state is InterviewsLoaded)
                            state.filtered.isEmpty
                                ? const SliverFillRemaining(
                                    child: EmptyInterviews(),
                                  )
                                : SliverPadding(
                                    padding: EdgeInsets.fromLTRB(
                                        20.w, 16.h, 20.w, 100.h),
                                    sliver: SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (ctx, i) {
                                          final iv = state.filtered[i];
                                          return InterviewCard(
                                            interview: iv,
                                            onCardTap: () =>
                                                _pushDetail(ctx, iv),
                                            onPrimaryAction:
                                                _primaryAction(ctx, iv),
                                            onSecondaryAction:
                                                _secondaryAction(ctx, iv),
                                          );
                                        },
                                        childCount: state.filtered.length,
                                      ),
                                    ),
                                  ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ── Bottom nav ──────────────────────────────────────────
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: GradientBottomNavbar(
                    selectedIndex: _navIndex,
                    onTap: _onNavTap,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  const _TabDelegate({
    required this.activeIndex,
    required this.onTabChanged,
    required this.bg,
  });

  final int activeIndex;
  final void Function(int) onTabChanged;
  final Color bg;

  @override
  double get minExtent => 52.h;
  @override
  double get maxExtent => 52.h;

  @override
  bool shouldRebuild(_TabDelegate old) =>
      old.activeIndex != activeIndex;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return Container(
      color: bg,
      padding: EdgeInsets.only(bottom: 8.h),
      child: InterviewTabs(
        activeIndex: activeIndex,
        onTabChanged: onTabChanged,
      ),
    );
  }
}
