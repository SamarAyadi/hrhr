import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

/// Bottom sheet for capturing a rejection or cancellation reason.
///
/// [title] — bold header text (e.g. "Rejected" or "Cancel")
/// [reasonLabel] — field label (e.g. "Rejection Reason" or "Cancelation Reason")
/// [hint] — text field hint
/// Returns the entered reason string or null if cancelled.
Future<String?> showReasonSheet(
  BuildContext context, {
  required String title,
  required String reasonLabel,
  required String hint,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    builder: (_) => _ReasonSheet(
      title: title,
      reasonLabel: reasonLabel,
      hint: hint,
    ),
  );
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({
    required this.title,
    required this.reasonLabel,
    required this.hint,
  });

  final String title;
  final String reasonLabel;
  final String hint;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final _ctrl = TextEditingController();
  bool _hasError = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    if (_ctrl.text.trim().isEmpty) {
      setState(() => _hasError = true);
      return;
    }
    Navigator.of(context).pop(_ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, bottom + 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE4E7EC),
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),

          // Title
          Center(
            child: Text(
              widget.title,
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A3E),
              ),
            ),
          ),
          SizedBox(height: 20.h),

          // Reason label
          Text(
            widget.reasonLabel,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1A3E),
            ),
          ),
          SizedBox(height: 10.h),

          // Text area
          TextField(
            controller: _ctrl,
            maxLines: 5,
            onChanged: (_) {
              if (_hasError) setState(() => _hasError = false);
            },
            cursorColor: AppColors.gradientMid,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: const Color(0xFF1A1A3E),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: const Color(0xFF9CA3AF),
              ),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: _hasError
                      ? AppColors.error
                      : const Color(0xFFE4E7EC),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: _hasError
                      ? AppColors.error
                      : const Color(0xFFE4E7EC),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: _hasError ? AppColors.error : AppColors.gradientMid,
                  width: 1.5,
                ),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              errorText: _hasError ? 'Please provide a reason' : null,
            ),
          ),
          SizedBox(height: 20.h),

          // Buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(null),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3FF),
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gradientMid,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: GestureDetector(
                  onTap: _send,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Send',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
