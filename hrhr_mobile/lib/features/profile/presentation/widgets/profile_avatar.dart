import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Circular avatar with gradient glow ring — matches Figma profile header.
///
/// [size] is the avatar diameter. The gradient border is 3dp; the glow
/// shadow extends ~12dp beyond the avatar edge.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.avatarUrl,
    required this.fullName,
    this.size,
    this.onTap,
    this.showCameraOverlay = false,
  });

  final String avatarUrl;
  final String fullName;
  final double? size;
  final VoidCallback? onTap;

  /// When true, shows a blue camera badge in the bottom-right corner
  /// (used on the Edit Profile screen).
  final bool showCameraOverlay;

  @override
  Widget build(BuildContext context) {
    final d = size ?? 110.r;
    final borderWidth = 3.r;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Glow shadow ───────────────────────────────────────────────
          Container(
            width: d + borderWidth * 2 + 14.r,
            height: d + borderWidth * 2 + 14.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gradientMid.withValues(alpha: 0.45),
                  blurRadius: 24.r,
                  spreadRadius: 4.r,
                ),
                BoxShadow(
                  color: AppColors.gradientStart.withValues(alpha: 0.25),
                  blurRadius: 36.r,
                  spreadRadius: 2.r,
                ),
              ],
            ),
          ),

          // ── Gradient ring ─────────────────────────────────────────────
          Container(
            width: d + borderWidth * 2,
            height: d + borderWidth * 2,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: Padding(
              padding: EdgeInsets.all(borderWidth),
              child: ClipOval(
                child: Image.network(
                  avatarUrl,
                  width: d,
                  height: d,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _Fallback(
                    name: fullName,
                    size: d,
                  ),
                ),
              ),
            ),
          ),

          // ── Camera overlay (Edit Profile) ─────────────────────────────
          if (showCameraOverlay)
            Positioned(
              bottom: 2.r,
              right: 2.r,
              child: Container(
                width: 30.r,
                height: 30.r,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF2196F3),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 16.r,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: AppColors.gradientMid.withValues(alpha: 0.2),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: GoogleFonts.poppins(
            fontSize: (size * 0.35).clamp(18, 48),
            color: AppColors.gradientMid,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
