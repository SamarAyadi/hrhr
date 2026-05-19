import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

/// A full-width button with the primary brand gradient.
///
/// Usage:
/// ```dart
/// GradientButton(
///   label: 'Sign In',
///   onPressed: () { },
/// )
/// ```
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.height,
    this.gradient = AppColors.primaryGradient,
    this.textStyle,
    this.prefix,
    this.suffix,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;
  final double? height;
  final LinearGradient gradient;
  final TextStyle? textStyle;
  final Widget? prefix;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final isActive = enabled && !isLoading;

    return GestureDetector(
      onTap: isActive ? onPressed : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isActive ? 1.0 : 0.55,
        child: Container(
          height: height ?? AppSpacing.buttonHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: isActive ? gradient : null,
            color: isActive ? null : AppColors.border,
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.gradientMid.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22.r,
                    height: 22.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (prefix != null) ...[
                        prefix!,
                        SizedBox(width: AppSpacing.sm),
                      ],
                      Text(
                        label,
                        style: textStyle ?? AppTypography.buttonLg,
                      ),
                      if (suffix != null) ...[
                        SizedBox(width: AppSpacing.sm),
                        suffix!,
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// An outlined variant that renders the gradient on text and border only.
class GradientOutlinedButton extends StatelessWidget {
  const GradientOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isActive = enabled && !isLoading;

    return GestureDetector(
      onTap: isActive ? onPressed : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isActive ? 1.0 : 0.55,
        child: Container(
          height: height ?? AppSpacing.buttonHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            gradient: AppColors.primaryGradient,
          ),
          child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull - 1.5),
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 22.r,
                      height: 22.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.gradientMid,
                        ),
                      ),
                    )
                  : ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) =>
                          AppColors.primaryGradient.createShader(bounds),
                      child: Text(
                        label,
                        style: AppTypography.buttonLg.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
