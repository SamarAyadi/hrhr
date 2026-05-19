import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../mock/mock_data.dart';
import '../../models/comment_model.dart';
import '../../models/workshot_model.dart';
import '../ws_colors.dart';

/// Opens the comments bottom sheet for a WorkShot.
void showCommentsSheet(BuildContext context, WorkshotModel workshot) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) => _CommentsSheetContent(
        workshot: workshot,
        scrollController: scrollController,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────

class _CommentsSheetContent extends StatefulWidget {
  const _CommentsSheetContent({
    required this.workshot,
    required this.scrollController,
  });

  final WorkshotModel workshot;
  final ScrollController scrollController;

  @override
  State<_CommentsSheetContent> createState() => _CommentsSheetContentState();
}

class _CommentsSheetContentState extends State<_CommentsSheetContent> {
  final _inputCtrl = TextEditingController();
  final _inputFocus = FocusNode();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comments = MockWorkshotsData.comments;
    final keyboardPadding = MediaQuery.viewInsetsOf(context).bottom;

    // B1 fix: build the sheet manually with Column(mainAxisSize: max) so the
    // dark background fills the full DraggableScrollableSheet height, and
    // Expanded makes the list grow to fill remaining space between header and input.
    return Container(
      decoration: BoxDecoration(
        color: WsColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max, // fill the sheet's constrained height
        children: [
          // ── Drag handle ────────────────────────────────────────────
          SizedBox(height: 12.h),
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: WsColors.textMuted,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 4.h),

          // ── Header ─────────────────────────────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Row(
              children: [
                Text(
                  '${widget.workshot.comments} Comments',
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    color: WsColors.textSecondary,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'Comments',
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: WsColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                // Balance the left-side text visually
                SizedBox(width: 80.w),
              ],
            ),
          ),
          Divider(color: WsColors.divider, height: 1),

          // ── Comment list — Expanded fills remaining sheet height ────
          Expanded(
            child: ListView.builder(
              controller: widget.scrollController,
              padding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              itemCount: comments.length,
              itemBuilder: (_, i) => CommentTile(comment: comments[i]),
            ),
          ),

          Divider(color: WsColors.divider, height: 1),

          // ── Input area — pinned at bottom, keyboard-safe ────────────
          AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.only(bottom: keyboardPadding),
            child: _CommentInput(
              controller: _inputCtrl,
              focusNode: _inputFocus,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class CommentTile extends StatelessWidget {
  const CommentTile({super.key, required this.comment});
  final CommentModel comment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 20.r,
            backgroundColor: WsColors.card,
            backgroundImage: comment.avatarUrl != null
                ? NetworkImage(comment.avatarUrl!)
                : null,
            child: comment.avatarUrl == null
                ? Icon(
                    Icons.person,
                    color: WsColors.textSecondary,
                    size: 16.r,
                  )
                : null,
          ),
          SizedBox(width: 10.w),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.fullName,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: WsColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.more_horiz,
                      color: WsColors.textSecondary,
                      size: 20.r,
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  comment.text,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    color: WsColors.textPrimary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Text(
                      comment.timeAgo,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color: WsColors.textSecondary,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Icon(
                      Icons.favorite_border_rounded,
                      color: WsColors.textSecondary,
                      size: 16.r,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${comment.likes}',
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color: WsColors.textSecondary,
                      ),
                    ),
                  ],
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

class _CommentInput extends StatelessWidget {
  const _CommentInput({
    required this.controller,
    required this.focusNode,
  });
  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: WsColors.surface,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: WsColors.inputBg,
                borderRadius: BorderRadius.circular(24.r),
              ),
              padding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  color: WsColors.textPrimary,
                ),
                decoration: InputDecoration.collapsed(
                  hintText: 'Add a comment…',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    color: WsColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          _InputIconButton(
            icon: Icons.emoji_emotions_outlined,
            onTap: () {},
          ),
          SizedBox(width: 4.w),
          _InputIconButton(
            icon: Icons.gif_box_outlined,
            onTap: () {},
          ),
          SizedBox(width: 4.w),
          _InputIconButton(
            icon: Icons.send_rounded,
            onTap: () {
              controller.clear();
              focusNode.unfocus();
            },
            gradient: true,
          ),
        ],
      ),
    );
  }
}

class _InputIconButton extends StatelessWidget {
  const _InputIconButton({
    required this.icon,
    required this.onTap,
    this.gradient = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(
          gradient: gradient ? WsColors.primaryGradient : null,
          color: gradient ? null : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20.r),
      ),
    );
  }
}
