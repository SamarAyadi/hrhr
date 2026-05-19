import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/gradient_button.dart';
import '../social_buttons_row.dart';

/// Step 1 of the Register flow.
/// Stateless — all controllers and the form key are owned by [RegisterScreen].
///
/// Fields: Full Name · Email · Password · Confirm Password
/// Footer: "Or sign up with" + social buttons + "Already have an account? Login"
class RegisterStepOne extends StatelessWidget {
  const RegisterStepOne({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    this.nameFocusNode,
    this.emailFocusNode,
    this.passwordFocusNode,
    this.confirmPasswordFocusNode,
    required this.hasInput,
    required this.onNext,
    required this.onLoginTap,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final FocusNode? nameFocusNode;
  final FocusNode? emailFocusNode;
  final FocusNode? passwordFocusNode;
  final FocusNode? confirmPasswordFocusNode;
  final bool hasInput;
  final VoidCallback onNext;
  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Subtitle ──────────────────────────────────────────────────
        Text(
          'Start your career journey with us today',
          style: AppTypography.bodyLg
              .copyWith(color: AppColors.hintText),
        ),
        SizedBox(height: AppSpacing.xl),

        // ── Card ──────────────────────────────────────────────────────
        Form(
          key: formKey,
          child: _AuthCard(
            child: Column(
              children: [
                AppTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: nameController,
                  focusNode: nameFocusNode,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Full name is required';
                    }
                    if (v.trim().length < 2) return 'At least 2 characters';
                    return null;
                  },
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Email',
                  hint: 'example@gmail.com',
                  controller: emailController,
                  focusNode: emailFocusNode,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email is required';
                    }
                    final re = RegExp(
                        r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$');
                    if (!re.hasMatch(v.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Password',
                  hint: '',
                  controller: passwordController,
                  focusNode: passwordFocusNode,
                  isPassword: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Password is required';
                    }
                    if (v.length < 6) {
                      return 'At least 6 characters required';
                    }
                    return null;
                  },
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Confirm Password',
                  hint: '',
                  controller: confirmPasswordController,
                  focusNode: confirmPasswordFocusNode,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (v != passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                  onSubmitted: (_) => onNext(),
                ),
                SizedBox(height: AppSpacing.xl),
                GradientButton(
                  label: 'Next',
                  onPressed: hasInput ? onNext : null,
                  enabled: hasInput,
                ),
                SizedBox(height: AppSpacing.xs),
              ],
            ),
          ),
        ),

        SizedBox(height: AppSpacing.xl),
        const OrSignInDivider(),
        SizedBox(height: AppSpacing.lg),
        const SocialButtonsRow(),
        SizedBox(height: AppSpacing.lg),
        Center(child: _LoginRow(onLoginTap: onLoginTap)),
        SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _LoginRow extends StatelessWidget {
  const _LoginRow({required this.onLoginTap});
  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Already have an account?  ',
            style: AppTypography.bodyMd),
        GestureDetector(
          onTap: onLoginTap,
          child: Text(
            'Login',
            style: AppTypography.labelLg.copyWith(
              color: AppColors.linkBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared white auth card (same shadow/radius as Login card)
// ─────────────────────────────────────────────────────────────────────────────

class _AuthCard extends StatelessWidget {
  const _AuthCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Public alias used by [RegisterStepTwo] to share the same card style.
class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => _AuthCard(child: child);
}
