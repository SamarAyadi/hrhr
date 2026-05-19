import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

class OnboardingButton extends StatefulWidget {
  const OnboardingButton({
    super.key,
    required this.label,
    required this.onTap,
    this.showArrow = false,
    this.isEnabled = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool showArrow;
  final bool isEnabled;
  final bool isLoading;

  @override
  State<OnboardingButton> createState() => _OnboardingButtonState();
}

class _OnboardingButtonState extends State<OnboardingButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 180),
      lowerBound: 0.96,
      upperBound: 1.0,
      value: 1.0,
    );
    _pressScale = _pressCtrl;
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.isEnabled && !widget.isLoading) _pressCtrl.reverse();
  }

  void _onTapUp(TapUpDetails _) {
    _pressCtrl.forward();
    if (widget.isEnabled && !widget.isLoading) widget.onTap();
  }

  void _onTapCancel() => _pressCtrl.forward();

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pressScale,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: Opacity(
          opacity: widget.isEnabled ? 1.0 : 0.55,
          child: Container(
            width: double.infinity,
            // Clamp ensures the button never drops below the 44dp HIG minimum
            // tap target on small devices (e.g. iPhone SE at 568pt height).
            height: 56.h.clamp(44.0, 64.0),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: widget.isEnabled
                  ? [
                      BoxShadow(
                        color: AppColors.gradientMid.withValues(alpha: 0.45),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: AppColors.gradientStart.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        if (widget.showArrow) ...[
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 20.r,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
