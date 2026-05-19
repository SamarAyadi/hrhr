import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ws_colors.dart';

/// Thin horizontal progress bar shown at the very bottom of a WorkShot card.
///
/// Phase 7: [value] is updated by the VideoPlayerController listener in
/// [WorkshotVideoCard] (real playback position). Falls back to
/// [WorkshotModel.progress] when no controller is available.
///
/// Intentionally has NO internal animation — let the caller drive [value]
/// at whatever rate the controller fires (typically ~1 Hz). Adding an
/// AnimatedContainer here would create a second, fighting timeline.
class WorkshotProgressBar extends StatelessWidget {
  const WorkshotProgressBar({super.key, required this.value});

  /// Current progress from 0.0 to 1.0.
  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final filled =
              constraints.maxWidth * value.clamp(0.0, 1.0);
          return Stack(
            children: [
              // ── Track ─────────────────────────────────────────────
              Container(
                width: double.infinity,
                height: 3.h,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              // ── Fill — no AnimatedContainer; parent drives the animation ──
              Container(
                width: filled,
                height: 3.h,
                decoration: BoxDecoration(
                  gradient: WsColors.primaryGradient,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
