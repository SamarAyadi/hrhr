import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../routes/app_router.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_toggle.dart';
import '../widgets/login_email_form.dart';
import '../widgets/login_phone_form.dart';
import '../widgets/social_buttons_row.dart';

/// Login screen — pixel-perfect Figma implementation wired to [AuthBloc].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _tab = 0; // 0 = Email, 1 = Phone

  final _formKey = GlobalKey<FormState>();

  final _emailCtrl = TextEditingController();
  final _emailPassCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _emailPassFocus = FocusNode();

  final _phoneCtrl = TextEditingController();
  final _phonePassCtrl = TextEditingController();
  final _phoneFocus = FocusNode();
  final _phonePassFocus = FocusNode();

  bool _hasInput = false;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _emailCtrl,
      _emailPassCtrl,
      _phoneCtrl,
      _phonePassCtrl,
    ]) {
      c.addListener(_checkInput);
    }
  }

  void _checkInput() {
    final next = _tab == 0
        ? _emailCtrl.text.isNotEmpty && _emailPassCtrl.text.isNotEmpty
        : _phoneCtrl.text.isNotEmpty && _phonePassCtrl.text.isNotEmpty;
    if (next != _hasInput) setState(() => _hasInput = next);
  }

  void _onTabChanged(int index) {
    setState(() {
      _tab = index;
      _hasInput = false;
      _formKey.currentState?.reset();
    });
  }

  void _onLogin() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Phone auth is not yet supported by the backend (email-only for now).
    if (_tab == 1) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Phone login coming soon. Please use your email.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    context.read<AuthBloc>().add(
          LoginRequested(
            email: _emailCtrl.text.trim(),
            password: _emailPassCtrl.text,
          ),
        );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _emailPassCtrl.dispose();
    _phoneCtrl.dispose();
    _phonePassCtrl.dispose();
    _emailFocus.dispose();
    _emailPassFocus.dispose();
    _phoneFocus.dispose();
    _phonePassFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(AppRoutes.employeeHome);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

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
                      _LoginHeader(),
                      SizedBox(height: AppSpacing.xl),

                      _LoginCard(
                        tab: _tab,
                        onTabChanged: isLoading ? null : _onTabChanged,
                        emailForm: LoginEmailForm(
                          emailController: _emailCtrl,
                          passwordController: _emailPassCtrl,
                          emailFocusNode: _emailFocus,
                          passwordFocusNode: _emailPassFocus,
                          onPasswordSubmitted: isLoading ? null : _onLogin,
                        ),
                        phoneForm: LoginPhoneForm(
                          phoneController: _phoneCtrl,
                          passwordController: _phonePassCtrl,
                          phoneFocusNode: _phoneFocus,
                          passwordFocusNode: _phonePassFocus,
                          onPasswordSubmitted: isLoading ? null : _onLogin,
                        ),
                        hasInput: _hasInput,
                        isLoading: isLoading,
                        onLogin: _onLogin,
                        onForgotPassword: isLoading
                            ? () {}
                            : () => context.go(AppRoutes.forgotPassword),
                      ),

                      SizedBox(height: AppSpacing.xl),
                      Center(child: _SignUpRow(enabled: !isLoading)),
                      SizedBox(height: AppSpacing.lg),
                      const OrSignInDivider(),
                      SizedBox(height: AppSpacing.lg),
                      const SocialButtonsRow(),
                      SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _LoginHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Login', style: AppTypography.displayMd),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Welcome back! Log in to get started',
          style: AppTypography.bodyLg
              .copyWith(color: AppColors.hintText),
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.tab,
    required this.onTabChanged,
    required this.emailForm,
    required this.phoneForm,
    required this.hasInput,
    required this.isLoading,
    required this.onLogin,
    required this.onForgotPassword,
  });

  final int tab;
  final ValueChanged<int>? onTabChanged;
  final Widget emailForm;
  final Widget phoneForm;
  final bool hasInput;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onForgotPassword;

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
          AuthToggle(
            selectedIndex: tab,
            onChanged: onTabChanged ?? (_) {},
          ),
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
              child: tab == 0 ? emailForm : phoneForm,
            ),
          ),

          SizedBox(height: AppSpacing.sm),
          _ForgotRow(onTap: onForgotPassword),
          SizedBox(height: AppSpacing.xl),

          GradientButton(
            label: 'Login',
            onPressed: hasInput && !isLoading ? onLogin : null,
            enabled: hasInput && !isLoading,
            isLoading: isLoading,
          ),
          SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _ForgotRow extends StatelessWidget {
  const _ForgotRow({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Text(
            'Forget Password?',
            style: AppTypography.labelLg
                .copyWith(color: AppColors.linkBlue),
          ),
        ),
      ),
    );
  }
}

class _SignUpRow extends StatelessWidget {
  const _SignUpRow({this.enabled = true});
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text("Don't have an account?  ",
            style: AppTypography.bodyMd),
        GestureDetector(
          onTap: enabled
              ? () => context.go(AppRoutes.register)
              : null,
          child: Text(
            'Sign Up',
            style: AppTypography.labelLg.copyWith(
              color: enabled
                  ? AppColors.linkBlue
                  : AppColors.hintText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
