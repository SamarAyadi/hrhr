import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';
import '../../data/models/upload_workshot_request.dart';
import '../bloc/upload_bloc.dart';
import '../widgets/upload_progress_overlay.dart';

/// Share WorkShot screen — matches the Figma reference.
///
/// Collects:
///   • Cover image (gallery pick or auto-thumbnail)
///   • Caption → title + description
///   • Position → skills[]
///   • Visibility (Job Type dropdown)
///
/// Dispatches [UploadStarted] to [UploadBloc] on submit.
/// Shows [UploadProgressOverlay] during upload.
/// On [UploadSuccess]: success sheet → auto-navigate to feed.
/// On [UploadError]: inline error + retry button.
class ShareWorkshotScreen extends StatefulWidget {
  const ShareWorkshotScreen({super.key, required this.args});

  final ShareWorkshotArgs args;

  @override
  State<ShareWorkshotScreen> createState() => _ShareWorkshotScreenState();
}

class _ShareWorkshotScreenState extends State<ShareWorkshotScreen> {
  final _captionCtrl = TextEditingController();
  final _positionCtrl = TextEditingController(text: 'UI / UX Designer');
  final _experienceCtrl = TextEditingController(text: '6');

  String _postType = 'Jobs';
  String _location = 'Remote';
  String _jobType = 'Full-Time';

  Uint8List? _coverImageBytes;
  String? _coverImagePath;
  bool _coverLoading = false;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Pre-load thumbnail if passed from the edit flow.
    if (widget.args.thumbnailBytes != null) {
      _coverImageBytes = widget.args.thumbnailBytes;
    }
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    _positionCtrl.dispose();
    _experienceCtrl.dispose();
    super.dispose();
  }

  // ── Actions ────────────────────────────────────────────────────────────

  Future<void> _pickCoverImage() async {
    // Guard against double-tap opening two picker sessions before the
    // loading spinner re-renders.
    if (_coverLoading) return;
    setState(() => _coverLoading = true);
    try {
      final img = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );
      if (!mounted) return;
      if (img != null) {
        final bytes = await img.readAsBytes();
        // Re-check mounted after the second async gap (readAsBytes) before
        // calling setState to avoid setState-after-dispose.
        if (!mounted) return;
        setState(() {
          _coverImageBytes = bytes;
          _coverImagePath = img.path;
        });
      }
    } finally {
      if (mounted) setState(() => _coverLoading = false);
    }
  }

  void _submit() {
    final caption = _captionCtrl.text.trim();
    if (caption.isEmpty) {
      _showSnack('Please add a caption before sharing.');
      return;
    }

    // Split caption: first sentence → title, rest → description.
    final parts = caption.split('\n');
    final title = parts.first;
    final description = parts.length > 1 ? parts.skip(1).join('\n') : caption;

    // Skills from Position field (comma-separated).
    final skills = _positionCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    // Visibility from Job Type.
    final visibility =
        _jobType == 'Full-Time' ? 'public' : 'private';

    context.read<UploadBloc>().add(
          UploadStarted(
            request: UploadWorkshotRequest(
              videoPath: widget.args.videoPath,
              title: title,
              description: description,
              skills: skills,
              visibility: visibility,
              thumbnailPath: _coverImagePath,
            ),
          ),
        );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF1C2434),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (_) => _SuccessSheet(
        onDone: () {
          // Capture the bloc reference BEFORE navigating away, because
          // context.go() disposes the BlocProvider scoped to this route.
          final bloc = context.read<UploadBloc>();
          Navigator.pop(context); // close sheet
          context.go(AppRoutes.employeeHome);
          bloc.add(const UploadReset());
        },
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UploadBloc, UploadState>(
      listener: (ctx, state) {
        if (state is UploadSuccess) {
          _showSuccessSheet();
        }
      },
      builder: (ctx, state) {
        return Stack(
          children: [
            _buildScaffold(state),
            // ── Upload progress overlay ──────────────────────────────
            if (state is UploadInProgress)
              Positioned.fill(
                child: UploadProgressOverlay(progress: state.progress),
              ),
          ],
        );
      },
    );
  }

  Widget _buildScaffold(UploadState state) {
    final isUploading = state is UploadInProgress;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        elevation: 0,
        leading: GestureDetector(
          onTap: isUploading ? null : () => context.pop(),
          child: Icon(Icons.arrow_back_ios_new_rounded,
              color: isUploading ? Colors.grey : Colors.white),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share WorkShot',
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              'Fill in the details below',
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: const Color(0xFF8895A8),
              ),
            ),
          ],
        ),
      ),
      body: AbsorbPointer(
        absorbing: isUploading,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16.w,
            8.h,
            16.w,
            MediaQuery.paddingOf(context).bottom + 16.h,
          ),
          children: [
            // ── Cover image upload ─────────────────────────────────
            _buildCoverUpload(),
            SizedBox(height: 16.h),

            // ── Caption / title ────────────────────────────────────
            _buildCaptionField(),
            SizedBox(height: 16.h),

            // ── Job details card ───────────────────────────────────
            _buildJobDetailsCard(),
            SizedBox(height: 16.h),

            // ── Error message ──────────────────────────────────────
            if (state is UploadError) _buildErrorCard(state.message),
            if (state is UploadError) SizedBox(height: 16.h),

            // ── Tip card ───────────────────────────────────────────
            _buildTipCard(),
            SizedBox(height: 24.h),

            // ── Buttons ────────────────────────────────────────────
            _buildButtons(state),
          ],
        ),
      ),
    );
  }

  // ── Section builders ───────────────────────────────────────────────────

  Widget _buildCoverUpload() {
    return GestureDetector(
      onTap: _pickCoverImage,
      child: Container(
        height: 140.h,
        decoration: BoxDecoration(
          color: const Color(0xFF141B29),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFF2A3547),
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: _coverLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF5334FE)))
            : _coverImageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15.r),
                    child: Image.memory(
                      _coverImageBytes!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C2434),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.upload_rounded,
                            color: Colors.white, size: 22.r),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Upload Cover Image',
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (b) =>
                            AppColors.primaryGradient.createShader(b),
                        child: Text(
                          'Add Cover Image',
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildCaptionField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141B29),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // # icon badge
          Container(
            width: 48.r,
            height: 48.r,
            margin: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.tag_rounded, color: Colors.white, size: 22.r),
          ),
          Expanded(
            child: TextField(
              controller: _captionCtrl,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.white,
              ),
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                hintText: 'Write a caption and add hashtags…',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  color: const Color(0xFF4E5D6E),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: 4.w, vertical: 12.h),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobDetailsCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141B29),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF2A3547)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header with gradient left border
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF5334FE), Color(0xFF2A3547)],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(
              'JOB DETAILS',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ),

          // Post Type
          _DetailRow(
            iconColor: const Color(0xFF5334FE),
            icon: Icons.work_outline_rounded,
            label: 'Post Type',
            value: _postType,
            showDropdown: true,
            onTap: () => _showDropdown(
              'Post Type',
              ['Jobs', 'Internship', 'Freelance', 'Volunteer'],
              (v) => setState(() => _postType = v),
            ),
          ),
          _Divider(),

          // Position (maps to skills)
          _DetailRow(
            iconColor: const Color(0xFF9B59B6),
            icon: Icons.person_outline_rounded,
            label: 'Position',
            isTextField: true,
            controller: _positionCtrl,
          ),
          _Divider(),

          // Experience Required
          _DetailRow(
            iconColor: const Color(0xFFE74C3C),
            icon: Icons.timer_outlined,
            label: 'Experience Required',
            value: '${_experienceCtrl.text} Years',
            showPlus: true,
            onPlusTap: () {
              final v = int.tryParse(_experienceCtrl.text) ?? 0;
              setState(() => _experienceCtrl.text = '${v + 1}');
            },
          ),
          _Divider(),

          // Work Location
          _DetailRow(
            iconColor: const Color(0xFF2ECC71),
            icon: Icons.location_on_outlined,
            label: 'Work Location',
            value: _location,
            showDropdown: true,
            onTap: () => _showDropdown(
              'Work Location',
              ['Remote', 'On-site', 'Hybrid'],
              (v) => setState(() => _location = v),
            ),
          ),
          _Divider(),

          // Job Type (maps to visibility)
          _DetailRow(
            iconColor: const Color(0xFF3498DB),
            icon: Icons.schedule_rounded,
            label: 'Job Type',
            value: _jobType,
            showDropdown: true,
            onTap: () => _showDropdown(
              'Job Type',
              ['Full-Time', 'Part-Time', 'Contract', 'Temporary'],
              (v) => setState(() => _jobType = v),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2336),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF2A3547)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF35D1FF), Color(0xFF5334FE)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.lightbulb_outline_rounded,
                color: Colors.white, size: 18.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'Tip: Add detailed job description to attract the best candidate. '
              'Include requirements, responsibilities, and benefits.',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1218),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF04438).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded,
              color: const Color(0xFFF04438), size: 20.r),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                  fontSize: 12.sp, color: const Color(0xFFF04438)),
            ),
          ),
          GestureDetector(
            onTap: _submit,
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(UploadState state) {
    final isUploading = state is UploadInProgress;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: isUploading ? null : () => context.pop(),
            child: Container(
              height: 52.h,
              decoration: BoxDecoration(
                color: const Color(0xFF1C2434),
                borderRadius: BorderRadius.circular(100.r),
                border: Border.all(color: const Color(0xFF2A3547)),
              ),
              child: Center(
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: isUploading ? null : _submit,
            child: Container(
              height: 52.h,
              decoration: BoxDecoration(
                gradient: isUploading
                    ? const LinearGradient(
                        colors: [Color(0xFF3A2B8A), Color(0xFF3A2B8A)])
                    : AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(100.r),
                boxShadow: isUploading
                    ? []
                    : [
                        BoxShadow(
                          color: AppColors.gradientMid.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Center(
                child: Text(
                  'Share Job Post',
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
    );
  }

  // ── Dropdown helper ────────────────────────────────────────────────────

  void _showDropdown(
      String title, List<String> options, void Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141B29),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 8.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 12.h),
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          SizedBox(height: 8.h),
          ...options.map(
            (o) => ListTile(
              title: Text(o,
                  style: GoogleFonts.poppins(
                      fontSize: 14.sp, color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                onSelected(o);
              },
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom + 8.h),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Supporting widgets
// ─────────────────────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.iconColor,
    required this.icon,
    required this.label,
    this.value,
    this.showDropdown = false,
    this.showPlus = false,
    this.isTextField = false,
    this.controller,
    this.onTap,
    this.onPlusTap,
  });

  final Color iconColor;
  final IconData icon;
  final String label;
  final String? value;
  final bool showDropdown;
  final bool showPlus;
  final bool isTextField;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final VoidCallback? onPlusTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 34.r,
              height: 34.r,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: iconColor, size: 18.r),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: const Color(0xFF8895A8),
                    ),
                  ),
                  isTextField
                      ? TextField(
                          controller: controller,
                          style: GoogleFonts.poppins(
                              fontSize: 13.sp, color: Colors.white),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                          ),
                        )
                      : Text(
                          value ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ],
              ),
            ),
            if (showDropdown)
              Icon(Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xFF8895A8), size: 18.r),
            if (showPlus)
              GestureDetector(
                onTap: onPlusTap,
                child: Container(
                  width: 28.r,
                  height: 28.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C2434),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.add_rounded,
                      color: Colors.white, size: 16.r),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: const Color(0xFF1F2B3D),
    );
  }
}

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet({required this.onDone});
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141B29),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(
        24.w,
        24.h,
        24.w,
        MediaQuery.paddingOf(context).bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Success icon
          Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, color: Colors.white, size: 36.r),
          ),
          SizedBox(height: 16.h),
          Text(
            'WorkShot Uploaded!',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Your WorkShot is live on the feed.',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: const Color(0xFF8895A8),
            ),
          ),
          SizedBox(height: 28.h),
          GestureDetector(
            onTap: onDone,
            child: Container(
              width: double.infinity,
              height: 52.h,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Center(
                child: Text(
                  'Back to Feed',
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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
