import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';

/// Renders a voice/audio message bubble.
///
/// When [isMine] is true the bubble uses the brand gradient background
/// (matching outgoing text bubbles). When false, it uses the incoming
/// bubble colours (white in light mode, dark glass in dark mode).
class VoiceMessageBubble extends StatefulWidget {
  const VoiceMessageBubble({
    super.key,
    required this.isMine,
    required this.durationDisplay,
    required this.timeDisplay,
  });

  final bool isMine;
  final String durationDisplay;
  final String timeDisplay;

  @override
  State<VoiceMessageBubble> createState() => _VoiceMessageBubbleState();
}

class _VoiceMessageBubbleState extends State<VoiceMessageBubble> {
  bool _isPlaying = false;

  void _toggle() => setState(() => _isPlaying = !_isPlaying);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMine = widget.isMine;

    final borderRadius = BorderRadius.only(
      topLeft: isMine ? Radius.circular(18.r) : Radius.circular(4.r),
      topRight: isMine ? Radius.circular(4.r) : Radius.circular(18.r),
      bottomLeft: Radius.circular(18.r),
      bottomRight: Radius.circular(18.r),
    );

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(
          left: isMine ? 60.w : 0,
          right: isMine ? 0 : 60.w,
          bottom: 6.h,
        ),
        child: Container(
          width: 220.w,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: isMine ? AppColors.primaryGradient : null,
            color: isMine
                ? null
                : (isDark ? const Color(0xFF1E2140) : Colors.white),
            borderRadius: borderRadius,
            boxShadow: isMine
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  // ── Play / Pause button ──────────────────────────────
                  GestureDetector(
                    onTap: _toggle,
                    child: Container(
                      width: 36.r,
                      height: 36.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isMine
                            ? Colors.white.withValues(alpha: 0.25)
                            : null,
                        gradient:
                            isMine ? null : AppColors.primaryGradient,
                      ),
                      child: Center(
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 22.r,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 8.w),

                  // ── Waveform ─────────────────────────────────────────
                  Expanded(
                    child: _WaveformBars(
                      isMine: isMine,
                      progress: _isPlaying ? 0.4 : 0.0,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 4.h),

              // ── Duration + Timestamp row ────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.durationDisplay,
                    style: GoogleFonts.poppins(
                      fontSize: 10.sp,
                      color: isMine
                          ? Colors.white.withValues(alpha: 0.7)
                          : (isDark
                              ? WsColors.textSecondary
                              : AppColors.hintText),
                    ),
                  ),
                  Text(
                    widget.timeDisplay,
                    style: GoogleFonts.poppins(
                      fontSize: 10.sp,
                      color: isMine
                          ? Colors.white.withValues(alpha: 0.7)
                          : (isDark
                              ? WsColors.textSecondary
                              : AppColors.hintText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Waveform bars ─────────────────────────────────────────────────────────────

class _WaveformBars extends StatelessWidget {
  const _WaveformBars({required this.isMine, required this.progress});

  final bool isMine;

  /// 0.0 → 1.0 simulates played/unplayed portions.
  final double progress;

  static const _heights = [
    6.0, 14.0, 22.0, 16.0, 12.0, 20.0, 8.0, 18.0,
    14.0, 6.0, 12.0, 20.0, 16.0, 10.0, 18.0, 12.0,
    6.0, 14.0, 10.0, 16.0,
  ];

  @override
  Widget build(BuildContext context) {
    final total = _heights.length;
    final played = (total * progress).round();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(total, (i) {
        final isPlayed = i < played;
        final Color barColor;

        if (isMine) {
          barColor = isPlayed
              ? Colors.white
              : Colors.white.withValues(alpha: 0.45);
        } else {
          barColor = isPlayed
              ? AppColors.gradientMid
              : AppColors.gradientMid.withValues(alpha: 0.35);
        }

        return Container(
          width: 2.5.w,
          height: _heights[i].h,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(2.r),
          ),
        );
      }),
    );
  }
}
