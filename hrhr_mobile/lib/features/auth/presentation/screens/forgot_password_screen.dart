import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/phone_pill_field.dart';
import '../../../../routes/app_router.dart';
import '../widgets/auth_toggle.dart';

/// Forget Password screen — pixel-perfect Figma implementation.
///
/// Layout:
///   Scaffold (background)
///    └─ SafeArea
///        └─ GestureDetector (dismiss keyboard)
///            └─ SingleChildScrollView
///                └─ Form
///                    └─ Column
///                        ├─ _Header (heading + subtitle)
///                        └─ _ForgotCard (card with toggle + field + Verify btn)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _tab = 0; // 0 = Email, 1 = Phone Number

  final _formKey = GlobalKey<FormState>();

  final _emailCtrl = TextEditingController();
  final _emailFocus = FocusNode();

  final _phoneCtrl = TextEditingController();
  final _phoneFocus = FocusNode();

  bool _hasInput = false;

  @override
  void initState() {
    super.initState();
    _emailCtrl.addListener(_checkInput);
    _phoneCtrl.addListener(_checkInput);
  }

  void _checkInput() {
    final next =
        _tab == 0 ? _emailCtrl.text.isNotEmpty : _phoneCtrl.text.isNotEmpty;
    if (next != _hasInput) setState(() => _hasInput = next);
  }

  void _onTabChanged(int index) {
    setState(() {
      _tab = index;
      _hasInput = false;
      _formKey.currentState?.reset();
    });
  }

  void _onVerify() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      final contact =
          _tab == 0 ? _emailCtrl.text.trim() : _phoneCtrl.text.trim();
      context.go(AppRoutes.otpVerification, extra: contact);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(),
                  SizedBox(height: AppSpacing.xl),
                  _ForgotCard(
                    tab: _tab,
                    onTabChanged: _onTabChanged,
                    emailField: _EmailField(
                      controller: _emailCtrl,
                      focusNode: _emailFocus,
                      onSubmitted: _onVerify,
                    ),
                    phoneField: _PhoneTabField(
                      controller: _phoneCtrl,
                      focusNode: _phoneFocus,
                    ),
                    hasInput: _hasInput,
                    onVerify: _onVerify,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Forget Password?', style: AppTypography.displayMd),
        SizedBox(height: AppSpacing.sm),
        Text(
          "Don't worry! It happens. Please enter the email associated "
          "with your account, or your phone number.",
          style:
              AppTypography.bodyLg.copyWith(color: AppColors.hintText),
        ),
      ],
    );
  }
}

class _ForgotCard extends StatelessWidget {
  const _ForgotCard({
    required this.tab,
    required this.onTabChanged,
    required this.emailField,
    required this.phoneField,
    required this.hasInput,
    required this.onVerify,
  });

  final int tab;
  final ValueChanged<int> onTabChanged;
  final Widget emailField;
  final Widget phoneField;
  final bool hasInput;
  final VoidCallback onVerify;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthToggle(selectedIndex: tab, onChanged: onTabChanged),
          SizedBox(height: AppSpacing.lg),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.03, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey<int>(tab),
              child: tab == 0 ? emailField : phoneField,
            ),
          ),

          SizedBox(height: AppSpacing.xl),
          GradientButton(
            label: 'Verify',
            onPressed: hasInput ? onVerify : null,
            enabled: hasInput,
          ),
          SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Email',
      hint: 'username@gmail.com',
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Email is required';
        final re = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$');
        if (!re.hasMatch(v.trim())) return 'Enter a valid email address';
        return null;
      },
      onSubmitted: (_) => onSubmitted(),
    );
  }
}

/// Phone tab: reuses the shared [PhonePillField] from core.
class _PhoneTabField extends StatelessWidget {
  const _PhoneTabField({
    required this.controller,
    required this.focusNode,
  });
  final TextEditingController controller;
  final FocusNode focusNode;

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
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
