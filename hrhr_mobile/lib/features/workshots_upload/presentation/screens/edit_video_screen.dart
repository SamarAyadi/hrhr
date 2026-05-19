import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';

/// Edit Video screen — matches the Figma "Edit Video" reference.
///
/// Features:
///   • Video preview with play/pause
///   • Timeline ruler (0s – 15s) with draggable blue trim bar (UI only)
///   • Action pills: Trim, Rotate, Volume
///   • 3×2 tool grid: Music, Voice, Effects, Text, Filters, Stickers
///   • "Export Video" gradient button → navigates to [ShareWorkshotScreen]
class EditVideoScreen extends StatefulWidget {
  const EditVideoScreen({super.key, required this.args});

  final EditUploadArgs args;

  @override
  State<EditVideoScreen> createState() => _EditVideoScreenState();
}

class _EditVideoScreenState extends State<EditVideoScreen> {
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
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white),
        ),
        title: Text(
          'Edit Video',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 16.h,
        ),
        children: [
          // ── Video preview ──────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GestureDetector(
              onTap: _togglePlay,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  height: 240.h,
                  color: const Color(0xFFD9D9D9),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_initialized)
                        FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: _ctrl.value.size.width,
                            height: _ctrl.value.size.height,
                            child: VideoPlayer(_ctrl),
                          ),
                        )
                      else if (_hasError)
                        Center(
                          child: Icon(Icons.broken_image_outlined,
                              color: Colors.grey, size: 48.r),
                        )
                      else
                        const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF5334FE)),
                        ),
                      // Play button overlay
                      if (!_initialized || !_ctrl.value.isPlaying)
                        Center(
                          child: Container(
                            width: 52.r,
                            height: 52.r,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.play_arrow_rounded,
                                color: const Color(0xFF5334FE), size: 28.r),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Time display ───────────────────────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF141B29),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${_fmt(_initialized ? _ctrl.value.position : Duration.zero)} / ${_fmt(_initialized ? _ctrl.value.duration : Duration.zero)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // ── Timeline section ───────────────────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: const Color(0xFF141B29),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 3.w,
                            height: 16.h,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Timeline',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Tap to trim • Pinch to zoom',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: const Color(0xFF8895A8),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // Ruler
                  _TimelineRuler(),
                  SizedBox(height: 6.h),

                  // Blue trim bar
                  _TrimBar(),
                  SizedBox(height: 6.h),

                  // Audio waveform (simulated)
                  _WaveformBar(),
                ],
              ),
            ),
          ),

          // ── Action pills ───────────────────────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            child: Row(
              children: [
                _ActionPill(
                  icon: Icons.content_cut_rounded,
                  label: 'Trim',
                  onTap: () => _placeholder('Trim'),
                ),
                SizedBox(width: 10.w),
                _ActionPill(
                  icon: Icons.rotate_right_rounded,
                  label: 'Rotate',
                  onTap: () => _placeholder('Rotate'),
                ),
                SizedBox(width: 10.w),
                _ActionPill(
                  icon: Icons.volume_up_outlined,
                  label: 'Volume',
                  onTap: () => _placeholder('Volume'),
                ),
              ],
            ),
          ),

          // ── Tool grid (2 rows × 3 cols) ───────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ToolCard(
                      icon: Icons.music_note_rounded,
                      label: 'Music',
                      gradient: AppColors.primaryGradient,
                      onTap: () => _placeholder('Music'),
                    ),
                    _ToolCard(
                      icon: Icons.mic_rounded,
                      label: 'Voice',
                      gradient: const LinearGradient(
                          colors: [Color(0xFF5334FE), Color(0xFFF530FF)]),
                      onTap: () => _placeholder('Voice'),
                    ),
                    _ToolCard(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Effects',
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFF3CAC), Color(0xFF784BA0)]),
                      onTap: () => _placeholder('Effects'),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ToolCard(
                      label: 'Text',
                      useTextIcon: true,
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFFB347), Color(0xFFFF5733)]),
                      onTap: () => _placeholder('Text'),
                    ),
                    _ToolCard(
                      icon: Icons.filter_vintage_outlined,
                      label: 'Filters',
                      gradient: const LinearGradient(
                          colors: [Color(0xFF5334FE), Color(0xFF35D1FF)]),
                      onTap: () => _placeholder('Filters'),
                    ),
                    _ToolCard(
                      icon: Icons.emoji_emotions_outlined,
                      label: 'Stickers',
                      gradient: const LinearGradient(
                          colors: [Color(0xFF784BA0), Color(0xFF5334FE)]),
                      onTap: () => _placeholder('Stickers'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Export button ──────────────────────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: GestureDetector(
              onTap: () {
                context.push(
                  AppRoutes.shareWorkshot,
                  extra: ShareWorkshotArgs(
                      videoPath: widget.args.videoPath,
                      thumbnailBytes: widget.args.thumbnailBytes),
                );
              },
              child: Container(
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
                child: Center(
                  child: Text(
                    'Export Video',
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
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

class _TimelineRuler extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final labels = ['0s', '3s', '6s', '9s', '12s', '15s'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: labels
          .map(
            (l) => Text(
              l,
              style: TextStyle(
                fontSize: 9.sp,
                color: const Color(0xFF8895A8),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _TrimBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF35D1FF), Color(0xFF5334FE)],
        ),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        children: [
          // Left handle
          Container(
            width: 16.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4.r),
                bottomLeft: Radius.circular(4.r),
              ),
            ),
            child: Center(
              child: Icon(Icons.drag_handle_rounded,
                  color: Colors.white, size: 12.r),
            ),
          ),
          const Spacer(),
          // Right handle
          Container(
            width: 16.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(4.r),
                bottomRight: Radius.circular(4.r),
              ),
            ),
            child: Center(
              child: Icon(Icons.drag_handle_rounded,
                  color: Colors.white, size: 12.r),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28.h,
      decoration: BoxDecoration(
        color: const Color(0xFF1C2434),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(
          36,
          (i) => Container(
            width: 2.w,
            height: (4 + (i % 7) * 3.5).h,
            decoration: BoxDecoration(
              color: const Color(0xFF8895A8).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(1.r),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: const Color(0xFF2A3547)),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16.r),
            SizedBox(width: 6.w),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
    this.useTextIcon = false,
  });

  final IconData? icon;
  final String label;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final bool useTextIcon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 88.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: const Color(0xFF1C2434),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: useTextIcon
                  ? Center(
                      child: ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (b) => gradient.createShader(b),
                        child: Text(
                          'T',
                          style: GoogleFonts.poppins(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (b) => gradient.createShader(b),
                        child: Icon(icon, size: 24.r, color: Colors.white),
                      ),
                    ),
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
