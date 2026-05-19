import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../routes/app_router.dart';
import '../../../employee_profile/data/repositories/employee_profile_repository_impl.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/register/register_step_one.dart';
import '../widgets/register/register_step_two.dart';

/// Two-step Create Account screen wired to [AuthBloc].
///
/// Step 1 → Full Name · Email · Password · Confirm Password
/// Step 2 → Phone · Job Title · Years of Experience · Location · Skills
///
/// Register flow:
///   1. "Create Account" dispatches [RegisterRequested] (auth fields only).
///   2. On [AuthAuthenticated]: immediately PUT /employees/me/profile
///      with Step 2 data (phone, headline, skills, location, experience).
///   3. On profile update success  → navigate to /employee-home.
///   4. On profile update failure  → show warning SnackBar,
///                                    still navigate to /employee-home
///                                    (user is logged in; profile can be
///                                     completed later from a dedicated
///                                     profile-edit screen — TODO Phase 5+).
///
/// NOTE: Step 2 fields are intentionally NOT sent to /auth/register.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // ── Step state ───────────────────────────────────────────────────────────
  int _step = 0;
  bool _goingForward = true;

  /// True while the profile PUT call is in flight (after auth success).
  bool _updatingProfile = false;

  // ── Form keys ────────────────────────────────────────────────────────────
  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  // ── Step 1 controllers + focus nodes ─────────────────────────────────────
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();
  final _confirmPassFocus = FocusNode();

  // ── Step 2 controllers + focus nodes ─────────────────────────────────────
  final _phoneCtrl = TextEditingController();
  final _jobTitleCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  final _phoneFocus = FocusNode();
  final _jobTitleFocus = FocusNode();
  final _skillsFocus = FocusNode();

  // ── Step 2 dropdown values ────────────────────────────────────────────────
  int? _yearsOfExperience;
  String? _location;

  // ── Input guard ───────────────────────────────────────────────────────────
  bool get _hasInput {
    if (_step == 0) {
      return _nameCtrl.text.isNotEmpty &&
          _emailCtrl.text.isNotEmpty &&
          _passCtrl.text.isNotEmpty &&
          _confirmPassCtrl.text.isNotEmpty;
    }
    return _phoneCtrl.text.isNotEmpty &&
        _jobTitleCtrl.text.isNotEmpty &&
        _yearsOfExperience != null &&
        _location != null;
  }

  @override
  void initState() {
    super.initState();
    for (final c in [
      _nameCtrl, _emailCtrl, _passCtrl, _confirmPassCtrl,
      _phoneCtrl, _jobTitleCtrl,
    ]) {
      c.addListener(_rebuild);
    }
  }

  void _rebuild() => setState(() {});

  // ── Navigation ────────────────────────────────────────────────────────────

  void _goToStep2() {
    FocusScope.of(context).unfocus();
    if (!(_formKey1.currentState?.validate() ?? false)) return;
    setState(() {
      _goingForward = true;
      _step = 1;
    });
  }

  void _goBack() {
    FocusScope.of(context).unfocus();
    setState(() {
      _goingForward = false;
      _step = 0;
    });
  }

  // ── Register ──────────────────────────────────────────────────────────────

  void _onCreateAccount() {
    FocusScope.of(context).unfocus();
    if (!(_formKey2.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
          RegisterRequested(
            fullName: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text,
            // role defaults to 'employee'
          ),
        );
  }

  // ── Profile update chain (runs after AuthAuthenticated) ───────────────────

  /// Converts the yearsOfExperience dropdown index to a human-readable string.
  ///
  /// Dropdown labels: 0='0', 1='1', …, 20='20+'.
  /// Index is stored as the int itself (0–20).
  String? _formatExperience(int? index) {
    if (index == null) return null;
    if (index == 0) return '0 years of experience';
    if (index == 1) return '1 year of experience';
    if (index == 20) return '20+ years of experience';
    return '$index years of experience';
  }

  /// Parses the comma-separated skills string into a clean list.
  List<String> _parseSkills(String raw) => raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  /// Called from the BlocListener once [AuthAuthenticated] is received.
  /// Runs the profile PUT, shows an error SnackBar on failure,
  /// then always navigates to [AppRoutes.employeeHome].
  Future<void> _updateProfileAndNavigate(BuildContext context) async {
    setState(() => _updatingProfile = true);

    try {
      await EmployeeProfileRepositoryImpl().updateMyProfile(
        headline: _jobTitleCtrl.text.trim().isNotEmpty
            ? _jobTitleCtrl.text.trim()
            : null,
        skills: _skillsCtrl.text.trim().isNotEmpty
            ? _parseSkills(_skillsCtrl.text)
            : null,
        location:
            (_location != null && _location!.isNotEmpty) ? _location : null,
        phone: _phoneCtrl.text.trim().isNotEmpty
            ? _phoneCtrl.text.trim()
            : null,
        experience: _formatExperience(_yearsOfExperience),
      );
    } catch (_) {
      // Profile update is non-fatal — user is already authenticated.
      // Show a warning but still proceed to home.
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Account created, but profile setup was not completed. '
              'You can update your profile later.',
            ),
            backgroundColor: AppColors.hintText,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
    } finally {
      if (mounted) setState(() => _updatingProfile = false);
    }

    if (!mounted) return;
    context.go(AppRoutes.employeeHome);
  }

  // ── Dispose ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _emailCtrl, _passCtrl, _confirmPassCtrl,
      _phoneCtrl, _jobTitleCtrl, _skillsCtrl,
    ]) {
      c.dispose();
    }
    for (final f in [
      _nameFocus, _emailFocus, _passFocus, _confirmPassFocus,
      _phoneFocus, _jobTitleFocus, _skillsFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // Auth succeeded — now chain the profile update.
          // Fire-and-forget: the async method handles its own loading state,
          // error SnackBar, and navigation.
          _updateProfileAndNavigate(context);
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
        // Show spinner on auth loading OR during the subsequent profile update.
        final isLoading = state is AuthLoading || _updatingProfile;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Static heading ─────────────────────────────────
                    Text('Create Account',
                        style: AppTypography.displayMd),
                    SizedBox(height: AppSpacing.xs),

                    // ── Animated step content ──────────────────────────
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: Offset(
                              _goingForward ? 0.04 : -0.04, 0),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeInOutCubic,
                        ));
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                              position: slide, child: child),
                        );
                      },
                      child: _step == 0
                          ? RegisterStepOne(
                              key: const ValueKey(0),
                              formKey: _formKey1,
                              nameController: _nameCtrl,
                              emailController: _emailCtrl,
                              passwordController: _passCtrl,
                              confirmPasswordController:
                                  _confirmPassCtrl,
                              nameFocusNode: _nameFocus,
                              emailFocusNode: _emailFocus,
                              passwordFocusNode: _passFocus,
                              confirmPasswordFocusNode:
                                  _confirmPassFocus,
                              hasInput: _hasInput,
                              onNext: isLoading ? () {} : _goToStep2,
                              onLoginTap: isLoading
                                  ? () {}
                                  : () => context.go(AppRoutes.login),
                            )
                          : RegisterStepTwo(
                              key: const ValueKey(1),
                              formKey: _formKey2,
                              phoneController: _phoneCtrl,
                              jobTitleController: _jobTitleCtrl,
                              skillsController: _skillsCtrl,
                              yearsOfExperience: _yearsOfExperience,
                              location: _location,
                              onYearsChanged: (v) =>
                                  setState(() => _yearsOfExperience = v),
                              onLocationChanged: (v) =>
                                  setState(() => _location = v),
                              phoneFocusNode: _phoneFocus,
                              jobTitleFocusNode: _jobTitleFocus,
                              skillsFocusNode: _skillsFocus,
                              hasInput: _hasInput,
                              isLoading: isLoading,
                              onPrevious: _goBack,
                              onCreate: _onCreateAccount,
                              onLoginTap: isLoading
                                  ? () {}
                                  : () => context.go(AppRoutes.login),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
