import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../models/workshot_model.dart';
import '../ws_colors.dart';

/// Vertical column of floating action buttons shown on the right side of a
/// WorkShot card: Like, Comment, Share, Save — each with an animated counter.
class FloatingActionColumn extends StatelessWidget {
  const FloatingActionColumn({
    super.key,
    required this.workshot,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
  });

  final WorkshotModel workshot;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: workshot.isLiked
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          count: _fmt(workshot.likes),
          color: workshot.isLiked ? Colors.pinkAccent : Colors.white,
          onTap: onLike,
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: Icons.chat_bubble_outline_rounded,
          count: _fmt(workshot.comments),
          onTap: onComment,
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: Icons.reply_rounded,
          count: _fmt(workshot.shares),
          onTap: onShare,
          iconFlip: true,
        ),
        SizedBox(height: 20.h),
        _ActionButton(
          icon: workshot.isSaved
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          count: _fmt(workshot.saves),
          color:
              workshot.isSaved ? AppColors.gradientEnd : Colors.white,
          onTap: onSave,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.icon,
    required this.count,
    required this.onTap,
    this.color = Colors.white,
    this.iconFlip = false,
  });

  final IconData icon;
  final String count;
  final VoidCallback onTap;
  final Color color;
  final bool iconFlip;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale;

  @override
  void initState() {
    super.initState();
    _scale = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.85,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    // B4 fix: guard every resume point so we never call setState after dispose.
    await _scale.reverse();
    if (!mounted) return;
    widget.onTap();
    if (!mounted) return;
    await _scale.forward();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: WsColors.actionButtonBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Center(
                child: widget.iconFlip
                    ? Transform(
                        alignment: Alignment.center,
                        transform:
                            Matrix4.identity()..scale(-1.0, 1.0, 1.0),
                        child: Icon(
                          widget.icon,
                          color: widget.color,
                          size: 22.r,
                        ),
                      )
                    : Icon(
                        widget.icon,
                        color: widget.color,
                        size: 22.r,
                      ),
              ),
            ),
            SizedBox(height: 4.h),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.5),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                widget.count,
                key: ValueKey(widget.count),
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
