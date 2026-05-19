import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';
import 'sheet_widgets.dart';

/// Bottom sheet — "Add Experience" — matches Figma exactly.
void showAddExperienceSheet(
  BuildContext context, {
  required void Function(ExperienceModel) onAdd,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    builder: (_) => _AddExperienceSheet(onAdd: onAdd),
  );
}

class _AddExperienceSheet extends StatefulWidget {
  const _AddExperienceSheet({required this.onAdd});

  final void Function(ExperienceModel) onAdd;

  @override
  State<_AddExperienceSheet> createState() => _AddExperienceSheetState();
}

class _AddExperienceSheetState extends State<_AddExperienceSheet> {
  final _jobTitleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isCurrentRole = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final exp = ExperienceModel(
      id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
      jobTitle: _jobTitleCtrl.text.trim(),
      company: _companyCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      startDate: _startDateCtrl.text.trim(),
      endDate: _isCurrentRole ? 'Present' : _endDateCtrl.text.trim(),
      isCurrentRole: _isCurrentRole,
      description:
          _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
    );
    widget.onAdd(exp);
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
                  'Add Experience',
                  style: GoogleFonts.poppins(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: pc.textPrimary,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              SheetLabel('Job Title', pc: pc),
              SizedBox(height: 6.h),
              SheetField(
                controller: _jobTitleCtrl,
                hint: 'e.g. Senior Product Designer',
                pc: pc,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 14.h),

              SheetLabel('Company Name', pc: pc),
              SizedBox(height: 6.h),
              SheetField(
                controller: _companyCtrl,
                hint: 'e.g. TechCorp Inc.',
                pc: pc,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 14.h),

              SheetLabel('Location', pc: pc),
              SizedBox(height: 6.h),
              SheetField(
                controller: _locationCtrl,
                hint: 'e.g. San Francisco, CA or Remote',
                pc: pc,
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
                          hint: 'e.g. 2021',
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
                          hint: 'e.g. 2023',
                          pc: pc,
                          enabled: !_isCurrentRole,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    setState(() => _isCurrentRole = !_isCurrentRole),
                child: Row(
                  children: [
                    SheetCheckbox(checked: _isCurrentRole, pc: pc),
                    SizedBox(width: 10.w),
                    Text(
                      'I currently work here',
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
