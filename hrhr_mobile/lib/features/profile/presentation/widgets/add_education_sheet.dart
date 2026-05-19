import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';
import 'sheet_widgets.dart';

/// Bottom sheet — "Add Education" — matches Figma exactly.
void showAddEducationSheet(
  BuildContext context, {
  required void Function(EducationModel) onAdd,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    builder: (_) => _AddEducationSheet(onAdd: onAdd),
  );
}

const _fieldOptions = [
  'Business',
  'Computer Science',
  'Design',
  'Engineering',
  'Marketing',
  'Psychology',
  'Other',
];

class _AddEducationSheet extends StatefulWidget {
  const _AddEducationSheet({required this.onAdd});

  final void Function(EducationModel) onAdd;

  @override
  State<_AddEducationSheet> createState() => _AddEducationSheetState();
}

class _AddEducationSheetState extends State<_AddEducationSheet> {
  final _schoolCtrl = TextEditingController();
  final _degreeCtrl = TextEditingController();
  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _selectedField;
  bool _isCurrentlyStudying = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _schoolCtrl.dispose();
    _degreeCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final edu = EducationModel(
      id: 'edu_${DateTime.now().millisecondsSinceEpoch}',
      school: _schoolCtrl.text.trim(),
      degree: _degreeCtrl.text.trim(),
      fieldOfStudy: _selectedField ?? 'Other',
      startDate: _startDateCtrl.text.trim(),
      endDate:
          _isCurrentlyStudying ? null : _endDateCtrl.text.trim(),
      isCurrentlyStudying: _isCurrentlyStudying,
      description:
          _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
    );
    widget.onAdd(edu);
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
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, bottom + 24.h),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SheetHandle(pc: pc),

              Center(
                child: Text(
                  'Add Education',
                  style: GoogleFonts.poppins(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: pc.textPrimary,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              SheetLabel('School', pc: pc),
              SizedBox(height: 6.h),
              SheetField(
                controller: _schoolCtrl,
                hint: 'e.g. Boston University',
                pc: pc,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 14.h),

              SheetLabel('Degree', pc: pc),
              SizedBox(height: 6.h),
              SheetField(
                controller: _degreeCtrl,
                hint: "e.g. Bachelor's",
                pc: pc,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 14.h),

              SheetLabel('Field of study', pc: pc),
              SizedBox(height: 6.h),
              _FieldOfStudyDropdown(
                pc: pc,
                value: _selectedField,
                onChanged: (v) => setState(() => _selectedField = v),
              ),
              SizedBox(height: 14.h),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SheetLabel('Start Date', pc: pc),
                        SizedBox(height: 6.h),
                        SheetField(
                          controller: _startDateCtrl,
                          hint: 'e.g. 2018',
                          pc: pc,
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SheetLabel('End Date', pc: pc),
                        SizedBox(height: 6.h),
                        SheetField(
                          controller: _endDateCtrl,
                          hint: 'e.g. 2022',
                          pc: pc,
                          enabled: !_isCurrentlyStudying,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(
                    () => _isCurrentlyStudying = !_isCurrentlyStudying),
                child: Row(
                  children: [
                    SheetCheckbox(checked: _isCurrentlyStudying, pc: pc),
                    SizedBox(width: 10.w),
                    Text(
                      'I am currently studying in this role',
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        color: pc.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.h),

              SheetLabel('Description', pc: pc),
              SizedBox(height: 6.h),
              SheetField(
                controller: _descCtrl,
                hint: '',
                pc: pc,
                maxLines: 4,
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
      ),
    );
  }
}

// ── Field of study dropdown ───────────────────────────────────────────────────

class _FieldOfStudyDropdown extends StatelessWidget {
  const _FieldOfStudyDropdown({
    required this.pc,
    required this.value,
    required this.onChanged,
  });

  final ProfileColors pc;
  final String? value;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: pc.isDark ? pc.inputBg : Colors.white,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(
            'e.g. Business',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: pc.textMuted,
            ),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: pc.textSecondary,
            size: 20.r,
          ),
          style: GoogleFonts.poppins(
            fontSize: 13.sp,
            color: pc.textPrimary,
          ),
          dropdownColor: pc.card,
          onChanged: onChanged,
          items: _fieldOptions
              .map((f) => DropdownMenuItem(value: f, child: Text(f)))
              .toList(),
        ),
      ),
    );
  }
}
