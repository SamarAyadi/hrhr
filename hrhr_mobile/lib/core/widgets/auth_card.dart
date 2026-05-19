import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

/// A centered card container used on all auth screens.
///
/// Provides:
/// - Safe area + keyboard-scroll handling
/// - Optional logo / top illustration slot
/// - Title + subtitle text
/// - Scrollable body for form fields
/// - Optional footer text row
///
/// Usage:
/// ```dart
/// AuthCard(
///   title: 'Welcome back',
///   subtitle: 'Sign in to continue',
///   body: Column(children: [...]),
/// )
/// ```
class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.topWidget,
    this.footer,
    this.showBackButton = false,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? topWidget;
  final Widget? footer;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showBackButton
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  margin: EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: AppSpacing.iconSm,
                    color: AppColors.heading,
                  ),
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom -
                    (showBackButton ? AppSpacing.appBarHeight : 0),
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (topWidget != null) ...[
                      Center(child: topWidget!),
                      SizedBox(height: AppSpacing.xl),
                    ],
                    _GradientLogo(),
                    SizedBox(height: AppSpacing.xl),
                    Text(title, style: AppTypography.h2),
                    if (subtitle != null) ...[
                      SizedBox(height: AppSpacing.xs),
                      Text(subtitle!, style: AppTypography.bodyMd),
                    ],
                    SizedBox(height: AppSpacing.xl),
                    body,
                    const Spacer(),
                    if (footer != null) ...[
                      SizedBox(height: AppSpacing.lg),
                      Center(child: footer!),
                    ],
                    SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small inline gradient logotype shown on every auth screen.
class _GradientLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) =>
          AppColors.primaryGradient.createShader(bounds),
      child: Text(
        'HRHR',
        style: AppTypography.h1.copyWith(
          fontSize: 32.sp,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

/// Reusable row used at the bottom of auth cards:
/// "Don't have an account?  Sign up"
class AuthFooterRow extends StatelessWidget {
  const AuthFooterRow({
    super.key,
    required this.question,
    required this.actionLabel,
    required this.onTap,
  });

  final String question;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(question, style: AppTypography.bodyMd),
        SizedBox(width: 4.w),
        GestureDetector(
          onTap: onTap,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) =>
                AppColors.primaryGradient.createShader(bounds),
            child: Text(
              actionLabel,
              style: AppTypography.labelLg.copyWith(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
