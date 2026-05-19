import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../models/notification_model.dart';
import '../ws_colors.dart';

/// Renders a single notification row.
///
/// - Interview / Post → gradient border card
/// - Announcement     → avatar replaced by a branded icon, plain border
class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.notification});

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    if (notification.hasGradientBorder) {
      return _GradientBorderCard(notification: notification);
    }
    return _PlainCard(notification: notification);
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _GradientBorderCard extends StatelessWidget {
  const _GradientBorderCard({required this.notification});
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: WsColors.surface,
          borderRadius: BorderRadius.circular(14.5.r),
        ),
        child: _CardContent(notification: notification),
      ),
    );
  }
}

class _PlainCard extends StatelessWidget {
  const _PlainCard({required this.notification});
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: WsColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: WsColors.divider),
      ),
      child: _CardContent(notification: notification),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _CardContent extends StatelessWidget {
  const _CardContent({required this.notification});
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          // ── Avatar or icon ──────────────────────────────────────
          _NotificationAvatar(notification: notification),
          SizedBox(width: 12.w),

          // ── Title + subtitle ────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: WsColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  notification.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: WsColors.textSecondary,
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

class _NotificationAvatar extends StatelessWidget {
  const _NotificationAvatar({required this.notification});
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    if (notification.type == NotificationType.announcement) {
      // Branded icon for announcements
      return Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          Icons.campaign_rounded,
          color: Colors.white,
          size: 24.r,
        ),
      );
    }

    final url = notification.avatarUrl;
    if (url == null) {
      return CircleAvatar(
        radius: 24.r,
        backgroundColor: WsColors.card,
        child: Icon(Icons.person, color: WsColors.textSecondary, size: 20.r),
      );
    }
    return CircleAvatar(
      radius: 24.r,
      backgroundColor: WsColors.card,
      backgroundImage: NetworkImage(url),
    );
  }
}
