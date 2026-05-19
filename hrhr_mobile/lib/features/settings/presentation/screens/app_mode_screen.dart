import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class AppModeScreen extends StatefulWidget {
  const AppModeScreen({super.key});

  @override
  State<AppModeScreen> createState() => _AppModeScreenState();
}

class _AppModeScreenState extends State<AppModeScreen> {
  late ThemeMode _selected;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsCubit>().state;
    _selected = s is SettingsLoaded ? s.themeMode : ThemeMode.system;
  }

  void _select(ThemeMode mode) {
    context.read<SettingsCubit>().setThemeMode(mode);
    setState(() => _selected = mode);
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
                        'Change App Mode',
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
                        'Appearance',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "Choose a theme that's easy on your eyes or set it to change automatically",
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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      _ModeOption(
                        icon: Icons.light_mode_outlined,
                        label: 'Light',
                        isSelected: _selected == ThemeMode.light,
                        onTap: () => _select(ThemeMode.light),
                      ),
                      SizedBox(height: 10.h),
                      _ModeOption(
                        icon: Icons.dark_mode_outlined,
                        label: 'Dark',
                        isSelected: _selected == ThemeMode.dark,
                        onTap: () => _select(ThemeMode.dark),
                      ),
                      SizedBox(height: 10.h),
                      _ModeOption(
                        icon: Icons.phone_android_rounded,
                        label: 'System Mode',
                        isSelected: _selected == ThemeMode.system,
                        onTap: () => _select(ThemeMode.system),
                      ),
                    ],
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

// ── Mode option tile ──────────────────────────────────────────────────────────

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: Colors.white),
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

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: isSelected
          ? Container(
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
                  child: content,
                ),
              ),
            )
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
