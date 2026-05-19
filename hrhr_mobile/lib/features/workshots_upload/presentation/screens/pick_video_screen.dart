import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';

/// Pick a Video screen — matches the Figma reference.
///
/// Displays a styled gallery grid (Today / Yesterday sections) with
/// tappable cells. Any cell or the top-right camera button opens the
/// native video gallery via [ImagePicker].
///
/// On successful selection, navigates to [EditScreen] with the local path.
class PickVideoScreen extends StatefulWidget {
  const PickVideoScreen({super.key});

  @override
  State<PickVideoScreen> createState() => _PickVideoScreenState();
}

class _PickVideoScreenState extends State<PickVideoScreen> {
  final _picker = ImagePicker();
  bool _picking = false;

  // Thumbnails for recently picked videos (populated from gallery).
  // In a full implementation this would be backed by photo_manager.
  // For Phase 8 we keep a lightweight stub list of 9 placeholders per section.
  static const int _gridCount = 9;

  Future<void> _openGallery() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 10),
      );
      if (!mounted) return;
      if (video == null) {
        setState(() => _picking = false);
        return;
      }
      await _onVideoSelected(video.path);
    } catch (_) {
      if (mounted) {
        _showError('Could not access the gallery. Check permissions.');
        setState(() => _picking = false);
      }
    }
  }

  Future<void> _onVideoSelected(String path) async {
    // Validate file format.
    final ext = path.split('.').last.toLowerCase();
    if (!{'mp4', 'mov', 'webm'}.contains(ext)) {
      _showError('Please select an MP4, MOV, or WebM file.');
      setState(() => _picking = false);
      return;
    }

    // Validate file size (≤ 100 MB).
    final file = File(path);
    final sizeInMB = await file.length() / (1024 * 1024);
    if (sizeInMB > 100) {
      _showError('Video must be 100 MB or smaller.');
      setState(() => _picking = false);
      return;
    }

    // Generate thumbnail before navigating so Edit screen can show preview.
    Uint8List? thumb;
    try {
      thumb = await VideoThumbnail.thumbnailData(
        video: path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 400,
        quality: 75,
      );
    } catch (_) {
      // Thumbnail generation is best-effort; proceed without it.
    }

    if (!mounted) return;
    setState(() => _picking = false);

    context.push(
      AppRoutes.editUpload,
      extra: EditUploadArgs(videoPath: path, thumbnailBytes: thumb),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF1C2434),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Column(
        children: [
          SizedBox(height: topPad),
          _buildTopBar(),
          _buildStatsRow(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                bottom: bottomPad + 80.h,
                top: 8.h,
              ),
              children: [
                _SectionHeader(label: 'Today'),
                _buildGrid(),
                SizedBox(height: 12.h),
                _SectionHeader(label: 'Yesterday'),
                _buildGrid(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        onAddTap: _openGallery,
        onCameraTap: () => context.push(AppRoutes.cameraUpload),
      ),
    );
  }

  // ── Sections ────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // "Recents ▼" dropdown
          GestureDetector(
            onTap: _openGallery,
            child: Row(
              children: [
                Text(
                  'Recents',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 22.r,
                ),
              ],
            ),
          ),

          // Camera shortcut
          GestureDetector(
            onTap: () => context.push(AppRoutes.cameraUpload),
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 20.r,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF141B29),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatCell(value: '2,847', label: 'Videos'),
          _VerticalDivider(),
          _StatCell(value: '48', label: 'Albums'),
          _VerticalDivider(),
          _StatCell(value: '124', label: 'Shared'),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4.h,
        crossAxisSpacing: 4.w,
        childAspectRatio: 0.75,
      ),
      itemCount: _gridCount,
      itemBuilder: (_, i) => _VideoCell(
        index: i,
        onTap: _openGallery,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        children: [
          Container(
            width: 3.w,
            height: 20.h,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.sp,
            color: const Color(0xFF8895A8),
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36.h,
      color: Colors.white.withValues(alpha: 0.08),
    );
  }
}

class _VideoCell extends StatelessWidget {
  const _VideoCell({required this.index, required this.onTap});
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          color: const Color(0xFF1C2434),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Placeholder gradient bg
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1C2434),
                      const Color(0xFF141B29),
                    ],
                  ),
                ),
              ),
              // Camera / video icon
              Center(
                child: Icon(
                  index == 0
                      ? Icons.videocam_rounded
                      : Icons.play_circle_outline_rounded,
                  color: Colors.white.withValues(alpha: 0.2),
                  size: 28.r,
                ),
              ),
              // Duration badge
              Positioned(
                bottom: 6.h,
                right: 6.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 5.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    '0:${((15 + index * 7) % 60).toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onAddTap, required this.onCameraTap});
  final VoidCallback onAddTap;
  final VoidCallback onCameraTap;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Container(
      color: const Color(0xFF080E1B),
      padding: EdgeInsets.only(bottom: bottomPad),
      height: 64.h + bottomPad,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Icon(Icons.home_rounded,
              color: const Color(0xFF8895A8), size: 26.r),
          Icon(Icons.chat_bubble_outline_rounded,
              color: const Color(0xFF8895A8), size: 26.r),
          // Centre "+" button
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              width: 48.r,
              height: 48.r,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gradientMid.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(Icons.add_rounded, color: Colors.white, size: 26.r),
            ),
          ),
          Icon(Icons.calendar_today_outlined,
              color: const Color(0xFF8895A8), size: 26.r),
          Icon(Icons.person_outline_rounded,
              color: const Color(0xFF8895A8), size: 26.r),
        ],
      ),
    );
  }
}
