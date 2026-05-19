import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ws_colors.dart';

/// Base wrapper for all dark-themed WorkShots bottom sheets.
/// Shows a drag handle and rounds the top corners.
///
/// Usage (inside showModalBottomSheet builder):
/// ```dart
/// GradientBottomSheet(child: MySheetContent())
/// ```
class GradientBottomSheet extends StatelessWidget {
  const GradientBottomSheet({
    super.key,
    required this.child,
    this.showDragHandle = true,
    this.backgroundColor,
    this.topPadding,
  });

  final Widget child;
  final bool showDragHandle;
  final Color? backgroundColor;
  final double? topPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? WsColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showDragHandle) ...[
            SizedBox(height: 12.h),
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: WsColors.textMuted,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
          ],
          SizedBox(height: topPadding ?? 0),
          child,
        ],
      ),
    );
  }
}
