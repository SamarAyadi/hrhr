import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    // Fade: 0 % → 30 % of total duration.
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
      ),
    );

    // Scale: spring entrance → subtle pulse → hold.
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.82, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: TweenSequence([
          TweenSequenceItem(
              tween: Tween(begin: 1.0, end: 1.05), weight: 40),
          TweenSequenceItem(
              tween: Tween(begin: 1.05, end: 1.0), weight: 60),
        ]),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: 45,
      ),
    ]).animate(_ctrl);

    // Glow: builds in between 10 % → 80 % then holds.
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.10, 0.80, curve: Curves.easeInOut),
      ),
    );

    _ctrl.addStatusListener(_onAnimationStatus);
    _ctrl.forward();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      context.read<SplashCubit>().onAnimationComplete();
    }
  }

  @override
  void dispose() {
    _ctrl.removeStatusListener(_onAnimationStatus);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashNavigate) {
          // Replace the entire navigation stack — no back button to splash.
          context.go(state.destination);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: isDark
                ? const BoxDecoration(color: Color(0xFF0D1117))
                : const BoxDecoration(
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
                  ),
            child: SafeArea(
              child: Center(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) => FadeTransition(
                    opacity: _fadeAnim,
                    child: ScaleTransition(
                      scale: _scaleAnim,
                      child: _LogoWithGlow(
                        glowValue: _glowAnim.value,
                        isDark: isDark,
                      ),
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

// ── Logo + radial glow ────────────────────────────────────────────────────────

class _LogoWithGlow extends StatelessWidget {
  const _LogoWithGlow({
    required this.glowValue,
    required this.isDark,
  });

  final double glowValue;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Radial colour glow behind the logo card.
        Container(
          width: 160.r,
          height: 160.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.gradientStart
                    .withValues(alpha: glowValue * 0.38),
                blurRadius: 100,
                spreadRadius: 40,
              ),
              BoxShadow(
                color: AppColors.gradientMid
                    .withValues(alpha: glowValue * 0.30),
                blurRadius: 80,
                spreadRadius: 24,
              ),
              BoxShadow(
                color: AppColors.gradientEnd
                    .withValues(alpha: glowValue * 0.18),
                blurRadius: 120,
                spreadRadius: 50,
              ),
            ],
          ),
        ),

        // Logo on a white rounded card so the JPEG blends cleanly on both
        // the light gradient background and the dark background.
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Image.asset(
              'assets/images/hrhr_logo.jpg',
              width: 220.r,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}
