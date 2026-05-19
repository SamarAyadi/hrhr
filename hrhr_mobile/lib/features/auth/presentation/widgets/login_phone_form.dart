import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/phone_pill_field.dart';

// Re-export shared types so existing imports from this file keep working.
export '../../../../core/widgets/phone_pill_field.dart'
    show Country, kCountries, CountryPickerSheet;

/// Phone mode form: unified phone pill + password.
/// Stateless — controllers are owned by [LoginScreen].
class LoginPhoneForm extends StatelessWidget {
  const LoginPhoneForm({
    super.key,
    required this.phoneController,
    required this.passwordController,
    this.phoneFocusNode,
    this.passwordFocusNode,
    this.onPasswordSubmitted,
  });

  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final FocusNode? phoneFocusNode;
  final FocusNode? passwordFocusNode;
  final VoidCallback? onPasswordSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        AppTextField(
          label: 'Password',
          hint: '',
          controller: passwordController,
          focusNode: passwordFocusNode,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          validator: (v) {
            if (v == null || v.isEmpty) return 'Password is required';
            if (v.length < 6) return 'At least 6 characters required';
            return null;
          },
          onSubmitted: (_) => onPasswordSubmitted?.call(),
        ),
      ],
    );
  }
}
