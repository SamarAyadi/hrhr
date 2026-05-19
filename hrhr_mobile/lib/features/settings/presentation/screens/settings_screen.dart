import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/setting_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                        'Settings',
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

                // ── Tiles ────────────────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Group 1
                        SettingTile(
                          icon: Icons.language_rounded,
                          label: 'Language',
                          onTap: () => context.push(AppRoutes.language),
                        ),
                        SizedBox(height: 10.h),
                        SettingTile(
                          icon: Icons.dark_mode_outlined,
                          label: 'App Mode',
                          onTap: () => context.push(AppRoutes.appMode),
                        ),
                        SizedBox(height: 10.h),
                        SettingTile(
                          icon: Icons.shield_outlined,
                          label: 'Sign in & Security',
                          onTap: () => _showComingSoon(context),
                        ),
                        SizedBox(height: 24.h),

                        // Group 2
                        SettingTile(
                          icon: Icons.receipt_long_outlined,
                          label: 'Privacy Policy',
                          onTap: () => _showComingSoon(context),
                        ),
                        SizedBox(height: 10.h),
                        SettingTile(
                          icon: Icons.help_outline_rounded,
                          label: 'Help',
                          onTap: () => _showComingSoon(context),
                        ),
                        SizedBox(height: 10.h),
                        SettingTile(
                          icon: Icons.delete_outline_rounded,
                          label: 'Delete Account',
                          onTap: () => _showDeleteDialog(context),
                        ),
                        SizedBox(height: 28.h),

                        // Logout
                        _LogoutButton(),
                        SizedBox(height: 16.h),
                      ],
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

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Coming soon',
          style: GoogleFonts.poppins(fontSize: 13.sp, color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF1C2434),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141B29),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Delete Account',
          style: GoogleFonts.poppins(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
          style: GoogleFonts.poppins(
            fontSize: 13.sp,
            color: const Color(0xFF8895A8),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: const Color(0xFF8895A8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Logout button ─────────────────────────────────────────────────────────────

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await context.read<SettingsCubit>().logout();
        if (!context.mounted) return;
        context.go(AppRoutes.login);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: const Color(0xFF141B29),
          borderRadius: BorderRadius.circular(14.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              size: 18.r,
              color: AppColors.error,
            ),
            SizedBox(width: 10.w),
            Text(
              'Logout',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
