import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';

/// Edit screen — matches the Figma "Edit" reference.
///
/// Features:
///   • Full video playback via [VideoPlayerController.file]
///   • Timeline scrubber (position / duration)
///   • Left-side tool buttons (Music, People, CC, Mic) — placeholder
///   • Bottom toolbar (Filters, Text, More) — placeholder
///   • "Continue to Edit >" gradient button → navigates to [EditVideoScreen]
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, required this.args});

  final EditUploadArgs args;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late VideoPlayerController _ctrl;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    _ctrl = VideoPlayerController.file(File(widget.args.videoPath));
    try {
      await _ctrl.initialize();
      _ctrl.setLooping(false);
      _ctrl.addListener(_onUpdate);
      if (mounted) setState(() => _initialized = true);
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onUpdate);
    _ctrl.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_ctrl.value.isPlaying) {
      _ctrl.pause();
    } else {
      _ctrl.play();
    }
  }

  void _placeholder(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label — coming soon'),
        backgroundColor: const Color(0xFF1C2434),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _position =>
      _initialized ? _ctrl.value.position.inMilliseconds.toDouble() : 0;
  double get _duration =>
      _initialized && _ctrl.value.duration.inMilliseconds > 0
          ? _ctrl.value.duration.inMilliseconds.toDouble()
          : 1;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Column(
        children: [
          SizedBox(height: topPad),

          // ── Title bar ──────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 36.r,
                    height: 36.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white,
                        size: 18),
                  ),
                ),
                const Expanded(child: SizedBox()),
                Text(
                  'Edit',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const Expanded(child: SizedBox()),
                SizedBox(width: 36.r),
              ],
            ),
          ),

          // ── Video preview + left tools ─────────────────────────────
          Expanded(
            child: Stack(
              children: [
                // Video preview card
                Positioned(
                  top: 8.h,
                  left: 56.w,
                  right: 0,
                  bottom: 80.h,
                  child: GestureDetector(
                    onTap: _togglePlay,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        color: const Color(0xFFD9D9D9),
                        child: _initialized
                            ? AspectRatio(
                                aspectRatio: _ctrl.value.aspectRatio,
                                child: VideoPlayer(_ctrl),
                              )
                            : _hasError
                                ? Center(
                                    child: Icon(Icons.broken_image_outlined,
                                        color: Colors.grey, size: 48.r))
                                : const Center(
                                    child: CircularProgressIndicator(
                                        color: Color(0xFF5334FE))),
                      ),
                    ),
                  ),
                ),

                // Play / pause button overlay (centered on preview)
                if (_initialized && !_ctrl.value.isPlaying)
                  Positioned(
                    left: 56.w,
                    right: 0,
                    top: 8.h,
                    bottom: 80.h,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 56.r,
                          height: 56.r,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.play_arrow_rounded,
                              color: const Color(0xFF5334FE), size: 32.r),
                        ),
                      ),
                    ),
                  ),

                // Left tool buttons
                Positioned(
                  left: 4.w,
                  top: 0,
                  bottom: 80.h,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SideTool(
                          icon: Icons.music_note_rounded,
                          gradient: AppColors.primaryGradient,
                          onTap: () => _placeholder('Music'),
                        ),
                        SizedBox(height: 12.h),
                        _SideTool(
                          icon: Icons.people_outline_rounded,
                          gradient: const LinearGradient(
                              colors: [Color(0xFF5334FE), Color(0xFFF530FF)]),
                          onTap: () => _placeholder('People'),
                        ),
                        SizedBox(height: 12.h),
                        _SideTool(
                          icon: Icons.closed_caption_outlined,
                          gradient: const LinearGradient(
                              colors: [Color(0xFFFF3CAC), Color(0xFF784BA0)]),
                          onTap: () => _placeholder('Captions'),
                        ),
                        SizedBox(height: 12.h),
                        _SideTool(
                          icon: Icons.mic_rounded,
                          gradient: const LinearGradient(
                              colors: [Color(0xFF5334FE), Color(0xFF35D1FF)]),
                          onTap: () => _placeholder('Voice'),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Progress + time labels ───────────────────────────
                Positioned(
                  bottom: 44.h,
                  left: 56.w,
                  right: 8.w,
                  child: Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3.h,
                          thumbShape: RoundSliderThumbShape(
                              enabledThumbRadius: 8.r),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: const Color(0xFFF530FF),
                          inactiveTrackColor:
                              Colors.white.withValues(alpha: 0.15),
                          thumbColor: Colors.white,
                        ),
                        child: Slider(
                          value: _position.clamp(0.0, _duration),
                          min: 0.0,
                          max: _duration,
                          onChanged: (v) {
                            _ctrl.seekTo(
                                Duration(milliseconds: v.toInt()));
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _initialized
                                  ? _fmt(_ctrl.value.position)
                                  : '0:00',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 12.sp),
                            ),
                            Text(
                              _initialized
                                  ? _fmt(_ctrl.value.duration)
                                  : '0:00',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 12.sp),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom toolbar + CTA ───────────────────────────────────
          Container(
            color: const Color(0xFF141B29),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ToolbarItem(
                  icon: Icons.auto_awesome_rounded,
                  label: 'Filters',
                  onTap: () => _placeholder('Filters'),
                ),
                _ToolbarItem(
                  label: 'Aa',
                  useText: true,
                  onTap: () => _placeholder('Text'),
                ),
                _ToolbarItem(
                  icon: Icons.more_horiz_rounded,
                  label: 'More',
                  onTap: () => _placeholder('More'),
                ),
              ],
            ),
          ),

          // ── Continue to Edit button ─────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, bottomPad + 12.h),
            child: GestureDetector(
              onTap: () {
                context.push(
                  AppRoutes.editVideoUpload,
                  extra: widget.args,
                );
              },
              child: Container(
                width: double.infinity,
                height: 52.h,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(100.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gradientMid.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Continue to Edit',
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white, size: 14.r),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SideTool extends StatelessWidget {
  const _SideTool(
      {required this.icon, required this.gradient, required this.onTap});
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: Colors.white, size: 18.r),
      ),
    );
  }
}

class _ToolbarItem extends StatelessWidget {
  const _ToolbarItem({
    this.icon,
    required this.label,
    required this.onTap,
    this.useText = false,
  });
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool useText;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (useText)
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: const Color(0xFF1C2434),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (b) =>
                      AppColors.primaryGradient.createShader(b),
                  child: Text(
                    'Aa',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: const Color(0xFF1C2434),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: Colors.white70, size: 20.r),
            ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
