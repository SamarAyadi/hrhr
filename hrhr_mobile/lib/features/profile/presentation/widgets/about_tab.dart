import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';

/// "About" tab content — biography card + company info tiles (for companies).
class AboutTab extends StatelessWidget {
  const AboutTab({super.key, required this.profile});

  final ProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── About card ─────────────────────────────────────────────────
          _AboutCard(profile: profile, pc: pc),

          // ── Company info tiles (only for company profiles) ─────────────
          if (profile.type == ProfileType.company) ...[
            SizedBox(height: 16.h),
            _CompanyInfoGrid(pc: pc),
          ],
        ],
      ),
    );
  }
}

// ── About bio card ────────────────────────────────────────────────────────────

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.profile, required this.pc});

  final ProfileModel profile;
  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: pc.card,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: pc.isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title with left purple accent bar
          Row(
            children: [
              Container(
                width: 3.w,
                height: 20.h,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'About',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: pc.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            profile.about ?? 'No bio yet.',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: pc.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Company info grid ─────────────────────────────────────────────────────────

class _CompanyInfoGrid extends StatelessWidget {
  const _CompanyInfoGrid({required this.pc});

  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _InfoTile(
                icon: Icons.people_alt_rounded,
                iconColor: const Color(0xFF5B93FF),
                iconBg: const Color(0xFFEEF3FF),
                label: 'SIZE',
                value: '1000–5000',
                pc: pc,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _InfoTile(
                icon: Icons.calendar_today_rounded,
                iconColor: const Color(0xFFFF6B35),
                iconBg: const Color(0xFFFFF0EB),
                label: 'FOUNDED',
                value: '2015',
                pc: pc,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _InfoTile(
                icon: Icons.business_rounded,
                iconColor: const Color(0xFF7C5CFC),
                iconBg: const Color(0xFFF0EBFF),
                label: 'TYPE',
                value: 'Private',
                pc: pc,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _InfoTile(
                icon: Icons.laptop_mac_rounded,
                iconColor: const Color(0xFFE94FAA),
                iconBg: const Color(0xFFFFF0F8),
                label: 'WORK',
                value: 'Remote Friendly',
                pc: pc,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _InfoTile(
          icon: Icons.language_rounded,
          iconColor: const Color(0xFF2DC38A),
          iconBg: const Color(0xFFEAFAF3),
          label: 'LANGUAGES',
          value: 'English, Spanish, French',
          pc: pc,
          fullWidth: true,
        ),
        SizedBox(height: 12.h),
        _InfoTile(
          icon: Icons.work_outline_rounded,
          iconColor: const Color(0xFFFF9800),
          iconBg: const Color(0xFFFFF8EE),
          label: 'INDUSTRY',
          value: 'Technology, SaaS, Cloud Computing',
          pc: pc,
          fullWidth: true,
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.pc,
    this.fullWidth = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final ProfileColors pc;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: pc.card,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: pc.isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: pc.isDark
                  ? iconColor.withValues(alpha: 0.15)
                  : iconBg,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: iconColor, size: 18.r),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 9.sp,
                    color: pc.textMuted,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    color: pc.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
