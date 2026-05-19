import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Email + password form section used when the Email tab is selected.
/// Stateless — controllers are owned by [LoginScreen].
/// No prefix icons — matches the Figma clean pill-field design.
class LoginEmailForm extends StatelessWidget {
  const LoginEmailForm({
    super.key,
    required this.emailController,
    required this.passwordController,
    this.emailFocusNode,
    this.passwordFocusNode,
    this.onPasswordSubmitted,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode? emailFocusNode;
  final FocusNode? passwordFocusNode;
  final VoidCallback? onPasswordSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Email',
          hint: 'example@gmail.com',
          controller: emailController,
          focusNode: emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Email is required';
            final re = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$');
            if (!re.hasMatch(v.trim())) return 'Enter a valid email address';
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
