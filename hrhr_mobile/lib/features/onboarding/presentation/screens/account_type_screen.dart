import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_router.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';
import '../widgets/account_type_card.dart';
import '../widgets/gradient_orb.dart';
import '../widgets/onboarding_button.dart';

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen>
    with SingleTickerProviderStateMixin {
  String? _selected;
  bool _isSubmitting = false;

  late final AnimationController _entryCtrl;
  late final Animation<double> _entryFade;
  late final Animation<Offset> _entrySlide;

  static const _types = [
    (code: 'employee', label: 'Personal', icon: Icons.person_outline_rounded),
    (
      code: 'employer',
      label: 'Company',
      icon: Icons.business_center_outlined
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill from a previous partial onboarding session.
    _selected = context.read<OnboardingCubit>().accountType;

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _entryFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut),
    );
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut),
    );
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selected == null || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    final cubit = context.read<OnboardingCubit>();
    cubit.selectAccountType(_selected!);
    // Navigation handled by BlocListener on OnboardingCompleted.
    cubit.complete().whenComplete(() {
      if (mounted) setState(() => _isSubmitting = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state is OnboardingCompleted) {
          // Replace full stack → user cannot back-navigate into onboarding.
          GoRouter.of(context).go(AppRoutes.login);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: _bgDecoration(isDark),
            child: SafeArea(
              child: FadeTransition(
                opacity: _entryFade,
                child: SlideTransition(
                  position: _entrySlide,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      children: [
                        SizedBox(height: 40.h),

                        // Gradient orb
                        const GradientOrb(icon: Icons.work_outline_rounded),

                        SizedBox(height: 24.h),

                        // Title
                        Text(
                          'Choose Your\nAccount Type',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w800,
                            color:
                                isDark ? Colors.white : AppColors.heading,
                            height: 1.25,
                          ),
                        ),

                        SizedBox(height: 10.h),

                        Text(
                          'Personalize your experience',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            color: isDark
                                ? const Color(0xFF8895A8)
                                : AppColors.hintText,
                          ),
                        ),

                        SizedBox(height: 44.h),

                        // Account type cards — side by side
                        Row(
                          children: _types.map((t) {
                            return Expanded(
                              child: Padding(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 6.w),
                                child: AccountTypeCard(
                                  icon: t.icon,
                                  label: t.label,
                                  isSelected: _selected == t.code,
                                  isDark: isDark,
                                  onTap: () => setState(
                                    () => _selected = t.code,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const Spacer(),

                        // Submit button
                        OnboardingButton(
                          label: 'Submit',
                          isEnabled: _selected != null,
                          isLoading: _isSubmitting,
                          onTap: _submit,
                        ),

                        SizedBox(height: 32.h),
                      ],
                    ),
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

// ── Shared background helper ──────────────────────────────────────────────────

BoxDecoration _bgDecoration(bool isDark) {
  if (isDark) {
    return const BoxDecoration(color: Color(0xFF0D1117));
  }
  return const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        Color(0xFFEDE8FF),
        Color(0xFFF8F5FF),
        Color(0xFFEEEBF6),
      ],
      stops: [0.0, 0.40, 1.0],
    ),
  );
}
