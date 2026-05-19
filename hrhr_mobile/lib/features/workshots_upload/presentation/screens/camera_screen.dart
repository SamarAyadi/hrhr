import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';

/// Camera screen — UI-only for Phase 8. Recording is not yet implemented.
///
/// Matches the Figma reference:
///   • Black full-screen camera preview area
///   • Top: X close | gradient flash bolt | rotate
///   • Left column: Music, Effects (magic wand), Grid buttons
///   • Bottom: Gallery thumbnail | neon shutter | flip camera
class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  void _placeholder(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label — coming soon'),
        backgroundColor: const Color(0xFF1C2434),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Black camera preview ─────────────────────────────────────
          const Positioned.fill(child: ColoredBox(color: Colors.black)),

          // ── Top bar ──────────────────────────────────────────────────
          Positioned(
            top: topPad + 8.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // X close
                Padding(
                  padding: EdgeInsets.only(left: 16.w),
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ),

                // Gradient flash bolt (centred)
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (b) =>
                      AppColors.primaryGradient.createShader(b),
                  child: Icon(Icons.bolt_rounded, size: 32.r,
                      color: Colors.white),
                ),

                // Rotate / flip
                Padding(
                  padding: EdgeInsets.only(right: 16.w),
                  child: GestureDetector(
                    onTap: () => _placeholder(context, 'Flip camera'),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.refresh_rounded,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Left tool column ─────────────────────────────────────────
          Positioned(
            left: 16.w,
            top: 0,
            bottom: 0,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ToolButton(
                    icon: Icons.music_note_rounded,
                    gradient: AppColors.primaryGradient,
                    onTap: () => _placeholder(context, 'Music'),
                  ),
                  SizedBox(height: 20.h),
                  _ToolButton(
                    icon: Icons.auto_awesome_rounded,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF530FF), Color(0xFF5334FE)],
                    ),
                    onTap: () => _placeholder(context, 'Effects'),
                  ),
                  SizedBox(height: 20.h),
                  _ToolButton(
                    icon: Icons.grid_view_rounded,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5334FE), Color(0xFF35D1FF)],
                    ),
                    onTap: () => _placeholder(context, 'Grid'),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom bar ───────────────────────────────────────────────
          Positioned(
            bottom: bottomPad + 16.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Gallery thumbnail
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: Icon(Icons.photo_library_rounded,
                        color: Colors.white, size: 22.r),
                  ),
                ),

                // Shutter button
                GestureDetector(
                  onTap: () => _placeholder(context, 'Record'),
                  child: Container(
                    width: 72.r,
                    height: 72.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gradientMid.withValues(alpha: 0.55),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 60.r,
                        height: 60.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [Colors.white, Color(0xFFE0D5FF)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Flip camera
                GestureDetector(
                  onTap: () => _placeholder(context, 'Switch camera'),
                  child: Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: Icon(Icons.flip_camera_ios_rounded,
                        color: Colors.white, size: 22.r),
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

// ─────────────────────────────────────────────────────────────────────────────

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
          color: Colors.white.withValues(alpha: 0.08),
        ),
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (b) => gradient.createShader(b),
          child: Icon(icon, size: 20.r, color: Colors.white),
        ),
      ),
    );
  }
}
