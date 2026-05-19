import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

/// Full-screen loading overlay with gradient spinner.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.35),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(24.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36.r,
                height: 36.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.gradientMid,
                  ),
                ),
              ),
              if (message != null) ...[
                SizedBox(height: 12.h),
                Text(
                  message!,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.bodyText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline, small gradient spinner for use inside buttons or lists.
class GradientSpinner extends StatelessWidget {
  const GradientSpinner({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.r,
      height: size.r,
      child: const CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.gradientMid),
      ),
    );
  }
}
