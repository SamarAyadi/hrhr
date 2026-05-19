import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../routes/app_router.dart';
import '../widgets/onboarding_button.dart';
import '../widgets/page_indicator.dart';

class OnboardingSlidesScreen extends StatefulWidget {
  const OnboardingSlidesScreen({super.key});

  @override
  State<OnboardingSlidesScreen> createState() =>
      _OnboardingSlidesScreenState();
}

class _OnboardingSlidesScreenState extends State<OnboardingSlidesScreen> {
  late final PageController _pageCtrl;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.push(AppRoutes.onboardingAccountType);
    }
  }

  void _skip() => context.push(AppRoutes.onboardingAccountType);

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
            child: Column(
              children: [
                // Skip button row
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 20.w, vertical: 12.h),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: _skip,
                      // 44dp minimum height satisfies HIG / Material tap-target
                      // guidelines on all screen sizes including iPhone SE.
                      child: SizedBox(
                        height: 44,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Center(
                            child: Text(
                              'Skip',
                              style: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? const Color(0xFF8895A8)
                                    : AppColors.hintText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Page content
                Expanded(
                  child: PageView(
                    controller: _pageCtrl,
                    onPageChanged: (p) => setState(() => _page = p),
                    children: [
                      _Slide1(isDark: isDark),
                      _Slide2(isDark: isDark),
                    ],
                  ),
                ),

                // Page indicator
                PageIndicator(count: 2, current: _page),

                SizedBox(height: 24.h),

                // Continue button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: OnboardingButton(
                    label: 'Continue',
                    showArrow: true,
                    onTap: _next,
                  ),
                ),

                SizedBox(height: 36.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Slide 1: Get Hired Through Video, Not CVs ─────────────────────────────────

class _Slide1 extends StatelessWidget {
  const _Slide1({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 8.h),

          // Gradient title: "Get Hired" is gradient, rest is dark
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                WidgetSpan(
                  baseline: TextBaseline.alphabetic,
                  alignment: PlaceholderAlignment.baseline,
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) =>
                        AppColors.primaryGradient.createShader(bounds),
                    child: Text(
                      'Get Hired',
                      style: GoogleFonts.poppins(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
                TextSpan(
                  text: ' Through\nVideo, Not CVs',
                  style: GoogleFonts.poppins(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.heading,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 18.h),

          Text(
            'Record a short video and let companies\ndiscover the real you',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: isDark
                  ? const Color(0xFF8895A8)
                  : AppColors.hintText,
              height: 1.6,
            ),
          ),

          SizedBox(height: 36.h),

          // Feature callout
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '✨',
                style: TextStyle(fontSize: 18.sp),
              ),
              SizedBox(width: 8.w),
              Text(
                'Join the next generation\nof hiring',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : AppColors.bodyText,
                  height: 1.5,
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}

// ── Slide 2: Show recruiters who you really are ───────────────────────────────

class _Slide2 extends StatelessWidget {
  const _Slide2({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 8.h),

          // Title: "Show recruiters who you" + gradient "really are"
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Show recruiters\nwho you ',
                  style: GoogleFonts.poppins(
                    fontSize: 30.sp,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.heading,
                    height: 1.25,
                  ),
                ),
                WidgetSpan(
                  baseline: TextBaseline.alphabetic,
                  alignment: PlaceholderAlignment.baseline,
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) =>
                        AppColors.primaryGradient.createShader(bounds),
                    child: Text(
                      'really are',
                      style: GoogleFonts.poppins(
                        fontSize: 30.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          Text(
            'Introduce yourself with a short video\nand showcase your skills.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: isDark
                  ? const Color(0xFF8895A8)
                  : AppColors.hintText,
              height: 1.6,
            ),
          ),

          SizedBox(height: 28.h),

          // Feature cards
          _FeatureCard(
            icon: Icons.play_circle_outline_rounded,
            title: 'Short Video Reels',
            subtitle: 'Create 30–60 second clips\nshowcasing your expertise',
            isDark: isDark,
          ),

          SizedBox(height: 12.h),

          _FeatureCard(
            icon: Icons.bolt_rounded,
            title: 'Skills & Experience',
            subtitle:
                'Highlight your abilities and share\nyour best work',
            isDark: isDark,
          ),

          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}

// ── Feature card widget ───────────────────────────────────────────────────────

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1C2434).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? const Color(0xFF1F2B3D)
              : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.0 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46.r,
            height: 46.r,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(14.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gradientMid.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22.r),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.heading,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: isDark
                        ? const Color(0xFF8895A8)
                        : AppColors.hintText,
                    height: 1.45,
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
