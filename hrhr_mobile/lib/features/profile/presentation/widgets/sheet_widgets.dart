import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../profile_colors.dart';

/// Shared sub-widgets used across all three bottom sheets
/// (Add Experience, Add Education, Add Skill).

// ── Label ─────────────────────────────────────────────────────────────────────

class SheetLabel extends StatelessWidget {
  const SheetLabel(this.text, {super.key, required this.pc});

  final String text;
  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: pc.textPrimary,
      ),
    );
  }
}

// ── Text field ────────────────────────────────────────────────────────────────

class SheetField extends StatelessWidget {
  const SheetField({
    super.key,
    required this.controller,
    required this.hint,
    required this.pc,
    this.maxLines = 1,
    this.validator,
    this.enabled = true,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hint;
  final ProfileColors pc;
  final int maxLines;
  final String? Function(String?)? validator;
  final bool enabled;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      autocorrect: false,
      cursorColor: AppColors.gradientMid,
      style: GoogleFonts.poppins(
        fontSize: 13.sp,
        color: pc.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          fontSize: 13.sp,
          color: pc.textMuted,
        ),
        filled: true,
        fillColor: pc.isDark ? pc.inputBg : Colors.white,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide.none,
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide(color: AppColors.gradientMid, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
              maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: maxLines > 1 ? 14.h : 0,
        ),
      ),
      validator: validator,
    );
  }
}

// ── Checkbox ──────────────────────────────────────────────────────────────────

class SheetCheckbox extends StatelessWidget {
  const SheetCheckbox({
    super.key,
    required this.checked,
    required this.pc,
  });

  final bool checked;
  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 20.r,
      height: 20.r,
      decoration: BoxDecoration(
        color: checked
            ? AppColors.gradientMid
            : pc.isDark
                ? pc.inputBg
                : Colors.white,
        border: Border.all(
          color: checked ? AppColors.gradientMid : pc.border,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: checked
          ? Icon(Icons.check_rounded, size: 13.r, color: Colors.white)
          : null,
    );
  }
}

// ── Cancel button ─────────────────────────────────────────────────────────────

class SheetCancelButton extends StatelessWidget {
  const SheetCancelButton({
    super.key,
    required this.pc,
    required this.onTap,
  });

  final ProfileColors pc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pc.isDark ? pc.card : Colors.white,
          border: Border.all(color: pc.border),
          borderRadius: BorderRadius.circular(50.r),
        ),
        child: Text(
          'Cancel',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: pc.textPrimary,
          ),
        ),
      ),
    );
  }
}

// ── Add button (gradient) ─────────────────────────────────────────────────────

class SheetAddButton extends StatelessWidget {
  const SheetAddButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(50.r),
        ),
        child: Text(
          'Add',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ── Drag handle ───────────────────────────────────────────────────────────────

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key, required this.pc});

  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12.h),
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: pc.isDark
              ? Colors.white24
              : const Color(0xFF1A1A2E).withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(100.r),
        ),
      ),
    );
  }
}
