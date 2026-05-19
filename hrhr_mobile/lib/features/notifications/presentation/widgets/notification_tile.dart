import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';
import '../../data/models/notification_model.dart';
import '../cubit/notifications_cubit.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.isDark,
  });

  final NotificationModel notification;
  final bool isDark;

  // ── Icon + colour per type ──────────────────────────────────────────────

  static IconData _iconFor(NotificationType t) => switch (t) {
        NotificationType.interviewRequest => Icons.calendar_today_outlined,
        NotificationType.interviewAccepted =>
          Icons.check_circle_outline_rounded,
        NotificationType.interviewDeclined => Icons.cancel_outlined,
        NotificationType.interviewCanceled => Icons.event_busy_outlined,
        NotificationType.message => Icons.chat_bubble_outline_rounded,
        NotificationType.profileView => Icons.visibility_outlined,
        NotificationType.savedCandidate => Icons.bookmark_outline_rounded,
        NotificationType.system => Icons.notifications_outlined,
      };

  static Color _colorFor(NotificationType t) => switch (t) {
        NotificationType.interviewRequest => const Color(0xFF5334FE),
        NotificationType.interviewAccepted => const Color(0xFF2CC56F),
        NotificationType.interviewDeclined => const Color(0xFFEF4444),
        NotificationType.interviewCanceled => const Color(0xFFF59E0B),
        NotificationType.message => const Color(0xFF35D1FF),
        NotificationType.profileView => const Color(0xFFF530FF),
        NotificationType.savedCandidate => const Color(0xFF5334FE),
        NotificationType.system => const Color(0xFF6B7280),
      };

  void _handleTap(BuildContext context) {
    context.read<NotificationsCubit>().markRead(notification.id);
    if (notification.actionRoute != null) {
      context.push(notification.actionRoute!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _colorFor(notification.type);
    final typeIcon = _iconFor(notification.type);
    final isUnread = !notification.isRead;

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) =>
          context.read<NotificationsCubit>().dismiss(notification.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded,
                color: Colors.white, size: 24.r),
            SizedBox(height: 4.h),
            Text(
              'Delete',
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      child: GestureDetector(
        onTap: () => _handleTap(context),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: isDark
                ? (isUnread
                    ? WsColors.card.withValues(alpha: 0.9)
                    : WsColors.card)
                : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: isDark
                ? Border.all(
                    color: isUnread
                        ? typeColor.withValues(alpha: 0.35)
                        : WsColors.divider,
                    width: isUnread ? 1.0 : 0.5,
                  )
                : null,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Leading avatar / icon ─────────────────────────────────
              _LeadingAvatar(
                avatarUrl: notification.avatarUrl,
                typeColor: typeColor,
                typeIcon: typeIcon,
                isDark: isDark,
              ),

              SizedBox(width: 12.w),

              // ── Content ───────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.heading,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        // Relative time + unread dot
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              notification.relativeTime,
                              style: GoogleFonts.poppins(
                                fontSize: 11.sp,
                                color: isDark
                                    ? WsColors.textSecondary
                                    : AppColors.hintText,
                              ),
                            ),
                            if (isUnread) ...[
                              SizedBox(width: 5.w),
                              Container(
                                width: 8.r,
                                height: 8.r,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: 4.h),

                    // Subtitle
                    Text(
                      notification.subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        color: isDark
                            ? WsColors.textSecondary
                            : AppColors.bodyText,
                        height: 1.45,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Optional CTA button
                    if (notification.ctaText != null) ...[
                      SizedBox(height: 10.h),
                      GestureDetector(
                        onTap: () => _handleTap(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            notification.ctaText!,
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Leading avatar / icon ─────────────────────────────────────────────────────

class _LeadingAvatar extends StatelessWidget {
  const _LeadingAvatar({
    required this.avatarUrl,
    required this.typeColor,
    required this.typeIcon,
    required this.isDark,
  });

  final String? avatarUrl;
  final Color typeColor;
  final IconData typeIcon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (avatarUrl != null) {
      // Person avatar with small type badge in bottom-right corner.
      return SizedBox(
        width: 50.r,
        height: 50.r,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 25.r,
              backgroundImage: NetworkImage(avatarUrl!),
              backgroundColor: typeColor.withValues(alpha: 0.15),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 20.r,
                height: 20.r,
                decoration: BoxDecoration(
                  color: typeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? WsColors.bg : Colors.white,
                    width: 1.5,
                  ),
                ),
                child: Icon(typeIcon, size: 11.r, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    // System / app notification: single gradient-tinted icon circle.
    return Container(
      width: 50.r,
      height: 50.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: typeColor.withValues(alpha: isDark ? 0.18 : 0.12),
      ),
      child: Icon(typeIcon, size: 22.r, color: typeColor),
    );
  }
}
