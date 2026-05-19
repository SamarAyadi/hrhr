import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ws_colors.dart';

/// Glassmorphic top bar for the WorkShots feed.
///
/// Layout (left → right):
///   Bell | Search  ·  Profile | All | Jobs tabs  ·  Sliders filter icon
///
/// The background uses BackdropFilter (blur + dark overlay) so the
/// video behind it remains visible.
class GlassTopBar extends StatelessWidget {
  const GlassTopBar({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onNotificationTap,
    required this.onSearchTap,
    required this.onFilterTap,
  });

  /// 0 = Profile, 1 = All, 2 = Jobs
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onNotificationTap;
  final VoidCallback onSearchTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: WsColors.topBarOverlay,
          padding: EdgeInsets.only(
            top: topPadding + 6.h,
            bottom: 10.h,
            left: 8.w, // reduced so icon padding provides the real margin
            right: 8.w,
          ),
          child: Row(
            children: [
              // ── Left icons ────────────────────────────────────────
              _GlassIconButton(
                icon: Icons.notifications_outlined,
                onTap: onNotificationTap,
              ),
              _GlassIconButton(
                icon: Icons.search_rounded,
                onTap: onSearchTap,
              ),

              // ── Center tab selector ───────────────────────────────
              Expanded(
                child: Center(
                  child: _TabSelector(
                    selectedIndex: selectedTab,
                    onChanged: onTabChanged,
                  ),
                ),
              ),

              // ── Right filter icon ─────────────────────────────────
              _GlassIconButton(
                icon: Icons.tune_rounded,
                onTap: onFilterTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// B6 fix: wrap in Padding so the minimum tap area is ≥ 44×44 dp.
class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.all(10.r), // 24(icon) + 2×10 = 44 dp tap target
        child: Icon(icon, color: Colors.white, size: 24.r),
      ),
    );
  }
}

/// "Profile | All | Jobs" tab row with animated weight for the active tab.
class _TabSelector extends StatelessWidget {
  const _TabSelector({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const _labels = ['Profile', 'All', 'Jobs'];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_labels.length * 2 - 1, (i) {
        // Separator
        if (i.isOdd) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Text(
              '|',
              style: TextStyle(
                color: WsColors.textMuted,
                fontSize: 14.sp,
              ),
            ),
          );
        }
        final tabIndex = i ~/ 2;
        final isActive = tabIndex == selectedIndex;
        return GestureDetector(
          onTap: () => onChanged(tabIndex),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h), // extra tap area
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive
                    ? Colors.white
                    : WsColors.textSecondary,
              ),
              child: Text(_labels[tabIndex]),
            ),
          ),
        );
      }),
    );
  }
}
