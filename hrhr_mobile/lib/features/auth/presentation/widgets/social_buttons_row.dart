import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';

/// Row of three circular social login buttons: Google, Facebook, Apple.
/// Matches the Figma design — white circles, subtle border + shadow.
class SocialButtonsRow extends StatelessWidget {
  const SocialButtonsRow({
    super.key,
    this.onGoogleTap,
    this.onFacebookTap,
    this.onAppleTap,
  });

  final VoidCallback? onGoogleTap;
  final VoidCallback? onFacebookTap;
  final VoidCallback? onAppleTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialCircleButton(
          onTap: onGoogleTap ?? () {},
          child: _GoogleIcon(),
        ),
        SizedBox(width: AppSpacing.lg),
        _SocialCircleButton(
          onTap: onFacebookTap ?? () {},
          child: _FacebookIcon(),
        ),
        SizedBox(width: AppSpacing.lg),
        _SocialCircleButton(
          onTap: onAppleTap ?? () {},
          child: Icon(
            Icons.apple_rounded,
            size: 26.r,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

// ── Circular button shell ─────────────────────────────────────────────────────

class _SocialCircleButton extends StatelessWidget {
  const _SocialCircleButton({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56.r,
        height: 56.r,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

// ── Inline Google "G" logo ────────────────────────────────────────────────────

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22.r,
      height: 22.r,
      child: CustomPaint(painter: _GooglePainter()),
    );
  }
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.clipPath(clipPath);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    const segments = [
      [Color(0xFFEA4335), 0.0, 90.0],
      [Color(0xFFFBBC05), 90.0, 90.0],
      [Color(0xFF34A853), 180.0, 90.0],
      [Color(0xFF4285F4), 270.0, 90.0],
    ];

    for (final seg in segments) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.72),
        _rad(seg[1] as double),
        _rad(seg[2] as double),
        false,
        Paint()
          ..color = seg[0] as Color
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.45
          ..strokeCap = StrokeCap.butt,
      );
    }

    // White center
    canvas.drawCircle(center, radius * 0.47, Paint()..color = Colors.white);

    // Blue horizontal bar (the "G" cutout)
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - radius * 0.18,
        radius * 0.9,
        radius * 0.36,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  double _rad(double deg) => deg * 3.14159265 / 180;

  @override
  bool shouldRepaint(_GooglePainter old) => false;
}

// ── Inline Facebook "f" logo ──────────────────────────────────────────────────

class _FacebookIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.r,
      height: 24.r,
      decoration: const BoxDecoration(
        color: Color(0xFF1877F2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          'f',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// "or sign in with" divider row. Exported alongside [SocialButtonsRow].
class OrSignInDivider extends StatelessWidget {
  const OrSignInDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('or sign in with', style: AppTypography.caption),
        ),
        const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
      ],
    );
  }
}
