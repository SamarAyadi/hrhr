import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/search_models.dart';
import '../../search_colors.dart';

/// Shows the search filters bottom sheet.
void showSearchFiltersSheet(
  BuildContext context, {
  required SearchFilters current,
  required void Function(SearchFilters) onApply,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    builder: (_) => _FiltersSheet(current: current, onApply: onApply),
  );
}

// ─────────────────────────────────────────────────────────────────────────────

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.current, required this.onApply});
  final SearchFilters current;
  final void Function(SearchFilters) onApply;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late bool _availableOnly;
  late String? _experienceLevel;
  late String? _workType;
  late String? _industry;

  static const _experienceLevels = ['Junior', 'Mid', 'Senior'];
  static const _workTypes = ['Remote', 'On-site', 'Hybrid'];
  static const _industries = [
    'Technology',
    'Design',
    'Marketing',
    'Finance',
    'Healthcare',
  ];

  @override
  void initState() {
    super.initState();
    _availableOnly = widget.current.availableOnly;
    _experienceLevel = widget.current.experienceLevel;
    _workType = widget.current.workType;
    _industry = widget.current.industry;
  }

  void _clear() {
    setState(() {
      _availableOnly = false;
      _experienceLevel = null;
      _workType = null;
      _industry = null;
    });
  }

  void _apply() {
    widget.onApply(
      SearchFilters(
        availableOnly: _availableOnly,
        experienceLevel: _experienceLevel,
        workType: _workType,
        industry: _industry,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final sc = SearchColors.of(context);
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: sc.surface.withValues(alpha: sc.isDark ? 0.92 : 0.97),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            border: Border(
              top: BorderSide(
                color: sc.border.withValues(alpha: 0.5),
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, bottomPad + 16.h),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Handle
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: sc.border,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: sc.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _clear,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 4.w, vertical: 10.h),
                      child: Text(
                        'Clear All',
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: AppColors.gradientMid,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // Availability toggle
              _SwitchRow(
                label: 'Available Only',
                value: _availableOnly,
                sc: sc,
                onChanged: (v) => setState(() => _availableOnly = v),
              ),
              SizedBox(height: 20.h),

              // Experience level
              _FilterSection(
                title: 'Experience Level',
                sc: sc,
                options: _experienceLevels,
                selected: _experienceLevel,
                onSelect: (v) =>
                    setState(() => _experienceLevel = v == _experienceLevel ? null : v),
              ),
              SizedBox(height: 20.h),

              // Work type
              _FilterSection(
                title: 'Work Type',
                sc: sc,
                options: _workTypes,
                selected: _workType,
                onSelect: (v) =>
                    setState(() => _workType = v == _workType ? null : v),
              ),
              SizedBox(height: 20.h),

              // Industry
              _FilterSection(
                title: 'Industry',
                sc: sc,
                options: _industries,
                selected: _industry,
                onSelect: (v) =>
                    setState(() => _industry = v == _industry ? null : v),
              ),
              SizedBox(height: 28.h),

              // Apply button
              GestureDetector(
                onTap: _apply,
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
                  child: Center(
                    child: Text(
                      'Apply Filters',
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
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.sc,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final SearchColors sc;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: sc.textPrimary,
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.gradientMid,
        ),
      ],
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.sc,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final String title;
  final SearchColors sc;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: sc.textSecondary,
            letterSpacing: 0.4,
          ),
        ),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: options.map((opt) {
            final isSelected = opt == selected;
            return GestureDetector(
              onTap: () => onSelect(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.gradientMid.withValues(alpha: 0.15)
                      : sc.chipBg,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.gradientMid
                        : sc.chipBorder,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  opt,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? AppColors.gradientMid
                        : sc.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
