import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

/// Shows the "Interview Accepted" success modal — matches Figma.
/// Returns when the user taps "Go to upcoming".
Future<void> showAcceptSuccessModal(
  BuildContext context, {
  required VoidCallback onGoToUpcoming,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black38,
    barrierDismissible: false,
    builder: (_) => _SuccessModal(onGoToUpcoming: onGoToUpcoming),
  );
}

class _SuccessModal extends StatefulWidget {
  const _SuccessModal({required this.onGoToUpcoming});
  final VoidCallback onGoToUpcoming;

  @override
  State<_SuccessModal> createState() => _SuccessModalState();
}

class _SuccessModalState extends State<_SuccessModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24.r),
            ),
            padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 28.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Glow badge icon
                _GlowCheckBadge(),
                SizedBox(height: 24.h),

                Text(
                  'Interview Accepted',
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A3E),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),

                Text(
                  'The interview will show in Upcoming section',
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    color: const Color(0xFF9CA3AF),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 28.h),

                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onGoToUpcoming();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: double.infinity,
                    height: 52.h,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Go to upcoming',
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowCheckBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 96.r,
          height: 96.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.gradientMid.withValues(alpha: 0.25),
                blurRadius: 32.r,
                spreadRadius: 8.r,
              ),
              BoxShadow(
                color: AppColors.gradientStart.withValues(alpha: 0.15),
                blurRadius: 20.r,
                spreadRadius: 4.r,
              ),
            ],
          ),
        ),
        // Badge shape (irregular circle-ish)
        Container(
          width: 80.r,
          height: 80.r,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.gradientMid.withValues(alpha: 0.15),
                AppColors.gradientStart.withValues(alpha: 0.1),
              ],
            ),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.gradientMid.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
        ),
        // Checkmark
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.gradientMid, AppColors.gradientStart],
          ).createShader(bounds),
          child: Icon(
            Icons.check_rounded,
            size: 40.r,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
