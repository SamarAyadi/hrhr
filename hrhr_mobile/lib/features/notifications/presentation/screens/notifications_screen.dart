import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';
import '../../data/models/notification_model.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';
import '../widgets/notification_filter_chip.dart';
import '../widgets/notification_tile.dart';
import '../widgets/notifications_empty.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0D1117) : AppColors.background;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              final loaded =
                  state is NotificationsLoaded ? state : null;
              final filter =
                  loaded?.filter ?? NotificationFilter.all;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),

                  // ── Header ──────────────────────────────────────────
                  _Header(
                    isDark: isDark,
                    hasUnread:
                        (loaded?.unreadCount ?? 0) > 0,
                    onMarkAll: () =>
                        context.read<NotificationsCubit>().markAllRead(),
                  ),

                  SizedBox(height: 16.h),

                  // ── Filter chips ─────────────────────────────────────
                  SizedBox(
                    height: 44.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      children: NotificationFilter.values.map((f) {
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: NotificationFilterChip(
                            label: f.label,
                            isActive: f == filter,
                            isDark: isDark,
                            onTap: () => context
                                .read<NotificationsCubit>()
                                .setFilter(f),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  SizedBox(height: 8.h),

                  // ── Main content ─────────────────────────────────────
                  Expanded(child: _Body(isDark: isDark, state: state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.isDark,
    required this.hasUnread,
    required this.onMarkAll,
  });

  final bool isDark;
  final bool hasUnread;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    final iconBg = isDark ? WsColors.card : Colors.white;
    final shadow = isDark
        ? <BoxShadow>[]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 8,
            ),
          ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
                boxShadow: shadow,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18.r,
                color: isDark ? Colors.white : AppColors.heading,
              ),
            ),
          ),

          SizedBox(width: 12.w),

          Text(
            'Notifications',
            style: GoogleFonts.poppins(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.heading,
            ),
          ),

          const Spacer(),

          // "Mark all as read" — only shown when there are unreads.
          if (hasUnread)
            GestureDetector(
              onTap: onMarkAll,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (b) =>
                    AppColors.primaryGradient.createShader(b),
                child: Text(
                  'Mark all read',
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Body (loading / error / empty / list) ─────────────────────────────────────

class _Body extends StatelessWidget {
  const _Body({required this.isDark, required this.state});

  final bool isDark;
  final NotificationsState state;

  @override
  Widget build(BuildContext context) {
    if (state is NotificationsLoading || state is NotificationsInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is NotificationsError) {
      return _ErrorView(
        isDark: isDark,
        message: (state as NotificationsError).message,
        onRetry: () => context.read<NotificationsCubit>().load(),
      );
    }

    final loaded = state as NotificationsLoaded;
    final grouped = loaded.grouped;

    if (grouped.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<NotificationsCubit>().refresh(),
        color: AppColors.gradientMid,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 400.h,
              child: NotificationsEmpty(isDark: isDark),
            ),
          ],
        ),
      );
    }

    // Flatten grouped map → mixed list of String headers + NotificationModel
    final items = <Object>[];
    for (final entry in grouped.entries) {
      items.add(entry.key);          // section header String
      items.addAll(entry.value);     // NotificationModel items
    }

    return RefreshIndicator(
      onRefresh: () => context.read<NotificationsCubit>().refresh(),
      color: AppColors.gradientMid,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 4.h, bottom: 24.h),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];

          if (item is String) {
            return _SectionHeader(label: item, isDark: isDark);
          }

          return NotificationTile(
            notification: item as NotificationModel,
            isDark: isDark,
          );
        },
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.isDark});

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: 16.w, right: 16.w, top: 16.h, bottom: 6.h),
      child: Row(
        children: [
          // Gradient left accent bar
          Container(
            width: 3.w,
            height: 16.h,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: isDark ? WsColors.textSecondary : AppColors.hintText,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.isDark,
    required this.message,
    required this.onRetry,
  });

  final bool isDark;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48.r,
              color:
                  isDark ? WsColors.textSecondary : AppColors.hintText,
            ),
            SizedBox(height: 12.h),
            Text(
              'Could not load notifications',
              style: GoogleFonts.poppins(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.heading,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: onRetry,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (b) =>
                    AppColors.primaryGradient.createShader(b),
                child: Text(
                  'Tap to retry',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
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
