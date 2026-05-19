import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../mock/mock_data.dart';
import '../../models/notification_model.dart';
import '../widgets/notification_card.dart';
import '../ws_colors.dart';

/// Notifications screen — grouped by date, segmented by type.
///
/// Matches the Figma "Notifications" screen:
///   • Dark background
///   • Back arrow + title
///   • "All | Announcement" segment tabs
///   • "You have N New Notifications" + "Read All" action
///   • Date-grouped list with gradient-left section headers
///   • Gradient-border cards (interview/post) and plain cards (announcement)
///
/// B5 fix: back navigation uses context.pop() (go_router) instead of
/// Navigator.of(context).pop(), which is incorrect for a pushed GoRouter route.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _tabIndex = 0; // 0 = All, 1 = Announcement
  late List<NotificationModel> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = MockWorkshotsData.notifications.toList();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  List<NotificationModel> get _filtered {
    if (_tabIndex == 0) return _notifications;
    return _notifications
        .where((n) => n.type == NotificationType.announcement)
        .toList();
  }

  int get _unreadCount =>
      _notifications.where((n) => !n.isRead).length;

  void _markAllRead() {
    setState(() {
      _notifications = _notifications
          .map((n) => NotificationModel(
                id: n.id,
                title: n.title,
                subtitle: n.subtitle,
                avatarUrl: n.avatarUrl,
                type: n.type,
                groupLabel: n.groupLabel,
                isRead: true,
              ))
          .toList();
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final filtered = _filtered;

    // Group notifications by label
    final Map<String, List<NotificationModel>> grouped = {};
    for (final n in filtered) {
      grouped.putIfAbsent(n.groupLabel, () => []).add(n);
    }

    return Scaffold(
      backgroundColor: WsColors.bg,
      body: Column(
        children: [
          // ── App bar ───────────────────────────────────────────────
          SizedBox(height: topPadding),
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            child: Row(
              children: [
                // B5 fix: use context.pop() for GoRouter-pushed routes.
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      color: WsColors.card,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: WsColors.textPrimary,
                      size: 18.r,
                    ),
                  ),
                ),
                SizedBox(width: 14.w),
                Text(
                  'Notifications',
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: WsColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // ── Segment tabs ──────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: _SegmentTabs(
              selectedIndex: _tabIndex,
              onChanged: (i) => setState(() => _tabIndex = i),
            ),
          ),
          SizedBox(height: 16.h),

          // ── Unread count + Read All ───────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'You have ',
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: WsColors.textSecondary,
                        ),
                      ),
                      TextSpan(
                        text:
                            '$_unreadCount New Notification${_unreadCount == 1 ? '' : 's'}',
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.gradientMid,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _markAllRead,
                  child: Text(
                    'Read All',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: WsColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // ── Grouped list ──────────────────────────────────────────
          Expanded(
            child: grouped.isEmpty
                ? Center(
                    child: Text(
                      'No notifications',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: WsColors.textSecondary,
                      ),
                    ),
                  )
                : ListView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w),
                    children: [
                      for (final entry in grouped.entries) ...[
                        _DateGroupHeader(label: entry.key),
                        SizedBox(height: 10.h),
                        ...entry.value.map(
                          (n) =>
                              NotificationCard(notification: n),
                        ),
                        SizedBox(height: 8.h),
                      ],
                      SizedBox(
                        height:
                            MediaQuery.paddingOf(context).bottom +
                                16.h,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// "All | Announcement" pill-style segment control.
class _SegmentTabs extends StatelessWidget {
  const _SegmentTabs({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const _labels = ['All', 'Announcement'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44.h,
      decoration: BoxDecoration(
        color: WsColors.card,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        children: List.generate(_labels.length, (i) {
          final isSelected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: isSelected
                      ? WsColors.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _labels[i],
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? WsColors.textPrimary
                              : WsColors.textSecondary,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          margin: EdgeInsets.only(top: 2.h),
                          width: 20.w,
                          height: 2.h,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius:
                                BorderRadius.circular(1.r),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Date section header with gradient left bar.
class _DateGroupHeader extends StatelessWidget {
  const _DateGroupHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3.w,
          height: 20.h,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: WsColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
