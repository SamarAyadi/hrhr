import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';
import 'sheet_widgets.dart';

/// Bottom sheet — "Add Skill" — matches Figma exactly.
void showAddSkillSheet(
  BuildContext context, {
  required void Function(SkillModel) onAdd,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    builder: (_) => _AddSkillSheet(onAdd: onAdd),
  );
}

const _suggestedSkills = [
  'UX Writing',
  'Figma',
  'Team Leadership',
  'Github',
  'Photoshop',
  'Excel',
];

class _AddSkillSheet extends StatefulWidget {
  const _AddSkillSheet({required this.onAdd});

  final void Function(SkillModel) onAdd;

  @override
  State<_AddSkillSheet> createState() => _AddSkillSheetState();
}

class _AddSkillSheetState extends State<_AddSkillSheet> {
  final _skillCtrl = TextEditingController();
  String? _selectedSuggestion;

  @override
  void dispose() {
    _skillCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _skillCtrl.text.trim().isNotEmpty
        ? _skillCtrl.text.trim()
        : _selectedSuggestion;
    if (title == null || title.isEmpty) return;

    final skill = SkillModel(
      id: 'sk_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      level: 'Proficient',
    );
    widget.onAdd(skill);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: pc.isDark ? pc.surface : const Color(0xFFF0EEFF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, bottom + 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHandle(pc: pc),

            Center(
              child: Text(
                'Add Skill',
                style: GoogleFonts.poppins(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: pc.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 20.h),

            Text(
              'Skill',
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: pc.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),

            TextField(
              controller: _skillCtrl,
              autocorrect: false,
              cursorColor: AppColors.gradientMid,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: pc.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Project Management',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  color: pc.textMuted,
                ),
                filled: true,
                fillColor: pc.isDark ? pc.inputBg : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(50.r),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(50.r),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(50.r),
                  borderSide:
                      BorderSide(color: AppColors.gradientMid, width: 1.5),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 18.w),
              ),
            ),
            SizedBox(height: 16.h),

            // ── Suggested chips ────────────────────────────────────────
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: _suggestedSkills.map((s) {
                final isSelected = _selectedSuggestion == s;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _selectedSuggestion = isSelected ? null : s;
                      if (!isSelected) _skillCtrl.text = s;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(
                        horizontal: 14.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.gradientMid.withValues(alpha: 0.12)
                          : pc.isDark
                              ? pc.chipBg
                              : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.gradientMid
                            : pc.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    child: Text(
                      s,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color: isSelected
                            ? AppColors.gradientMid
                            : pc.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 28.h),

            Row(
              children: [
                Expanded(
                  child: SheetCancelButton(
                    pc: pc,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(child: SheetAddButton(onTap: _submit)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
