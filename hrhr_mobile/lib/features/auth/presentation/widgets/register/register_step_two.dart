import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/gradient_button.dart';
import '../../../../../core/widgets/phone_pill_field.dart';
import 'experience_dropdown.dart';
import 'location_dropdown.dart';
import 'register_step_one.dart' show AuthCard;

/// Step 2 of the Register flow.
/// Stateless — all controllers/values are owned by [RegisterScreen].
///
/// Fields: Phone · Job Title · Years of Experience · Location · Skills
/// Buttons: Previous (outlined) | Create Account (gradient)
class RegisterStepTwo extends StatelessWidget {
  const RegisterStepTwo({
    super.key,
    required this.formKey,
    required this.phoneController,
    required this.jobTitleController,
    required this.skillsController,
    required this.yearsOfExperience,
    required this.location,
    required this.onYearsChanged,
    required this.onLocationChanged,
    this.phoneFocusNode,
    this.jobTitleFocusNode,
    this.skillsFocusNode,
    required this.hasInput,
    this.isLoading = false,
    required this.onPrevious,
    required this.onCreate,
    required this.onLoginTap,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController jobTitleController;
  final TextEditingController skillsController;
  final int? yearsOfExperience;
  final String? location;
  final ValueChanged<int?> onYearsChanged;
  final ValueChanged<String?> onLocationChanged;
  final FocusNode? phoneFocusNode;
  final FocusNode? jobTitleFocusNode;
  final FocusNode? skillsFocusNode;
  final bool hasInput;

  /// True while [AuthBloc] is processing the register request.
  /// Disables the Create Account button and shows a spinner.
  final bool isLoading;

  final VoidCallback onPrevious;
  final VoidCallback onCreate;
  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Subtitle ──────────────────────────────────────────────────
        Text(
          'Tell us more about your experience',
          style: AppTypography.bodyLg
              .copyWith(color: AppColors.hintText),
        ),
        SizedBox(height: AppSpacing.xl),

        // ── Card ──────────────────────────────────────────────────────
        Form(
          key: formKey,
          child: AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Phone number
                Text(
                  'Phone Number',
                  style: AppTypography.labelLg
                      .copyWith(color: AppColors.hintText),
                ),
                SizedBox(height: AppSpacing.xs),
                PhonePillField(
                  controller: phoneController,
                  focusNode: phoneFocusNode,
                  textInputAction: TextInputAction.next,
                ),

                SizedBox(height: AppSpacing.md),

                // Job title
                AppTextField(
                  label: 'Job Title',
                  hint: 'e.g. Software Developer',
                  controller: jobTitleController,
                  focusNode: jobTitleFocusNode,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Job title is required';
                    }
                    return null;
                  },
                ),

                SizedBox(height: AppSpacing.md),

                // Years of experience
                ExperienceDropdown(
                  value: yearsOfExperience,
                  onChanged: onYearsChanged,
                ),

                SizedBox(height: AppSpacing.md),

                // Location
                LocationDropdown(
                  value: location,
                  onChanged: onLocationChanged,
                ),

                SizedBox(height: AppSpacing.md),

                // Skills (optional)
                AppTextField(
                  label: 'Skills (comma separated)',
                  hint: 'e.g. React, Node.js, TypeScript',
                  controller: skillsController,
                  focusNode: skillsFocusNode,
                  textInputAction: TextInputAction.done,
                ),

                SizedBox(height: AppSpacing.xl),

                // ── Two-button row ────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: _OutlinedPillButton(
                        label: 'Previous',
                        onTap: isLoading ? null : onPrevious,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        label: 'Create Account',
                        onPressed:
                            hasInput && !isLoading ? onCreate : null,
                        enabled: hasInput && !isLoading,
                        isLoading: isLoading,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
              ],
            ),
          ),
        ),

        SizedBox(height: AppSpacing.lg),
        Center(child: _LoginRow(onLoginTap: onLoginTap)),
        SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({
    required this.label,
    required this.onTap,
  });
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: onTap != null ? 1.0 : 0.45,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: AppSpacing.buttonHeight,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius:
                BorderRadius.circular(AppSpacing.radiusFull),
            border:
                Border.all(color: AppColors.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: AppTypography.buttonLg.copyWith(
                color: AppColors.bodyText,
              ),
            ),
          ),
        ),
      ),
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
