import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsCubit>().state;
    _selected = s is SettingsLoaded ? s.language : 'en';
  }

  void _save() {
    context.read<SettingsCubit>().setLanguage(_selected);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.darkGradient),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── App bar ──────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: const BoxDecoration(
                            color: Color(0xFF141B29),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 24.r,
                          ),
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Text(
                        'Select language',
                        style: GoogleFonts.poppins(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 28.h),

                // ── Section header ────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'App Language',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'See buttons, titles, and other texts in your preferred language.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: const Color(0xFF8895A8),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // ── Options ───────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        _LangOption(
                          label: 'English',
                          flagEmoji: '🇬🇧',
                          isSelected: _selected == 'en',
                          onTap: () => setState(() => _selected = 'en'),
                        ),
                        SizedBox(height: 10.h),
                        _LangOption(
                          label: 'French',
                          flagEmoji: '🇫🇷',
                          isSelected: _selected == 'fr',
                          onTap: () => setState(() => _selected = 'fr'),
                        ),
                        SizedBox(height: 10.h),
                        _LangOption(
                          label: 'Arabic',
                          flagEmoji: '🇸🇦',
                          isSelected: _selected == 'ar',
                          onTap: () => setState(() => _selected = 'ar'),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Save button ───────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
                  child: GestureDetector(
                    onTap: _save,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 54.h,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(50.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Save',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Language option tile ──────────────────────────────────────────────────────

class _LangOption extends StatelessWidget {
  const _LangOption({
    required this.label,
    required this.flagEmoji,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String flagEmoji;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = _OptionRow(label: label, flagEmoji: flagEmoji);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: isSelected
          ? _GradientBorder(child: content)
          : Container(
              height: 56.h,
              decoration: BoxDecoration(
                color: const Color(0xFF141B29),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: content,
            ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.label, required this.flagEmoji});

  final String label;
  final String flagEmoji;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Text(flagEmoji, style: TextStyle(fontSize: 22.sp)),
          SizedBox(width: 14.w),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gradient border wrapper — 1.5 px gradient stroke, dark inner fill.
class _GradientBorder extends StatelessWidget {
  const _GradientBorder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141B29),
            borderRadius: BorderRadius.circular(12.5.r),
          ),
          child: child,
        ),
      ),
    );
  }
}
