import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_router.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/gradient_orb.dart';
import '../widgets/language_card.dart';
import '../widgets/onboarding_button.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with SingleTickerProviderStateMixin {
  String? _selected;
  bool _isConfirming = false;

  late final AnimationController _entryCtrl;
  late final Animation<double> _entryFade;
  late final Animation<Offset> _entrySlide;

  static const _languages = [
    (code: 'ar', name: 'Arabic', flag: '🇦🇪'),
    (code: 'en', name: 'English', flag: '🇬🇧'),
    (code: 'fr', name: 'French', flag: '🇫🇷'),
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill from a previous partial onboarding session.
    _selected = context.read<OnboardingCubit>().language;

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _entryFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut),
    );
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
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

  Future<void> _confirm() async {
    if (_selected == null || _isConfirming) return;
    setState(() => _isConfirming = true);

    final cubit = context.read<OnboardingCubit>();
    final router = GoRouter.of(context);

    cubit.selectLanguage(_selected!);
    await cubit.confirmLanguage();

    if (!mounted) return;
    setState(() => _isConfirming = false);
    // Use go() so language is replaced on the stack — prevents a second
    // slides instance if the user backs to language and re-confirms.
    router.go(AppRoutes.onboardingSlides);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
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

                      // Gradient orb with translation icon.
                      const GradientOrb(icon: Icons.translate_rounded),

                      SizedBox(height: 24.h),

                      // Title
                      Text(
                        'Choose Your\nLanguage',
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

                      // Subtitle
                      Text(
                        'Personalise your experience',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: isDark
                              ? const Color(0xFF8895A8)
                              : AppColors.hintText,
                        ),
                      ),

                      SizedBox(height: 36.h),

                      // Language options
                      for (final lang in _languages)
                        Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: LanguageCard(
                            flag: lang.flag,
                            name: lang.name,
                            isSelected: _selected == lang.code,
                            isDark: isDark,
                            onTap: () =>
                                setState(() => _selected = lang.code),
                          ),
                        ),

                      const Spacer(),

                      // Confirm button — enabled only when a language is selected.
                      OnboardingButton(
                        label: 'Confirm & Continue',
                        isEnabled: _selected != null,
                        isLoading: _isConfirming,
                        // Wrap async callback in void closure to satisfy
                        // VoidCallback — discards the returned Future safely.
                        onTap: () { _confirm(); },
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
