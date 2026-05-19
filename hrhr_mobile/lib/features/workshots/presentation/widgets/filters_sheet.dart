import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/workshots_filter_model.dart';
import '../ws_colors.dart';
import 'gradient_bottom_sheet.dart';

/// Opens the filters bottom sheet.
void showFiltersSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.40,
      maxChildSize: 0.90,
      expand: false,
      builder: (ctx, scrollController) => _FiltersSheetContent(
        scrollController: scrollController,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────

class _FiltersSheetContent extends StatefulWidget {
  const _FiltersSheetContent({required this.scrollController});
  final ScrollController scrollController;

  @override
  State<_FiltersSheetContent> createState() => _FiltersSheetContentState();
}

class _FiltersSheetContentState extends State<_FiltersSheetContent> {
  WorkshotsFilter _filter = const WorkshotsFilter();

  // Dropdown expansion state
  bool _availabilityOpen = false;
  bool _jobTypeOpen = false;
  bool _skillsOpen = false;

  static const _availabilityOptions = ['Available only', 'All'];
  static const _jobTypeOptions = [
    'Engineer',
    'Designer',
    'Product Manager',
    'Data Scientist',
    'Marketing',
    'Sales',
  ];
  static const _skillsOptions = [
    'project management',
    'Flutter',
    'React',
    'Python',
    'Design',
    'Leadership',
  ];

  @override
  Widget build(BuildContext context) {
    return GradientBottomSheet(
      child: SingleChildScrollView(
        controller: widget.scrollController,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title ───────────────────────────────────────────────
            Center(
              child: Text(
                'Filters',
                style: GoogleFonts.poppins(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: WsColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // ── Availability ─────────────────────────────────────────
            _FilterSectionLabel(label: 'Availability'),
            SizedBox(height: 8.h),
            _FilterDropdown(
              value: _filter.availability,
              isOpen: _availabilityOpen,
              options: _availabilityOptions,
              onTap: () =>
                  setState(() => _availabilityOpen = !_availabilityOpen),
              onSelect: (v) => setState(() {
                _filter = _filter.copyWith(availability: v);
                _availabilityOpen = false;
              }),
            ),
            SizedBox(height: 20.h),

            // ── Job Type ─────────────────────────────────────────────
            _FilterSectionLabel(label: 'Job Type'),
            SizedBox(height: 8.h),
            _FilterDropdown(
              value: _filter.jobType ?? 'Select job type',
              isOpen: _jobTypeOpen,
              options: _jobTypeOptions,
              onTap: () =>
                  setState(() => _jobTypeOpen = !_jobTypeOpen),
              onSelect: (v) => setState(() {
                _filter = _filter.copyWith(jobType: v);
                _jobTypeOpen = false;
              }),
            ),
            SizedBox(height: 20.h),

            // ── Experience ───────────────────────────────────────────
            _FilterSectionLabel(label: 'Experience'),
            SizedBox(height: 8.h),
            _ExperienceStepper(
              years: _filter.experienceYears,
              onIncrement: () => setState(() => _filter =
                  _filter.copyWith(
                      experienceYears: (_filter.experienceYears) + 1)),
              onDecrement: () {
                if (_filter.experienceYears > 0) {
                  setState(() => _filter = _filter.copyWith(
                      experienceYears: (_filter.experienceYears) - 1));
                }
              },
            ),
            SizedBox(height: 20.h),

            // ── Skills ───────────────────────────────────────────────
            _FilterSectionLabel(label: 'Skills'),
            SizedBox(height: 8.h),
            _FilterDropdown(
              value: _filter.skills ?? 'ex: project management',
              isOpen: _skillsOpen,
              options: _skillsOptions,
              onTap: () =>
                  setState(() => _skillsOpen = !_skillsOpen),
              onSelect: (v) => setState(() {
                _filter = _filter.copyWith(skills: v);
                _skillsOpen = false;
              }),
              hintStyle: true,
            ),
            SizedBox(height: 32.h),

            // ── Apply button ─────────────────────────────────────────
            GestureDetector(
              onTap: () => Navigator.of(context).pop(_filter),
              child: Container(
                height: 52.h,
                decoration: BoxDecoration(
                  gradient: WsColors.primaryGradient,
                  borderRadius: BorderRadius.circular(100.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5334FE).withValues(alpha: 0.35),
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
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _FilterSectionLabel extends StatelessWidget {
  const _FilterSectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: WsColors.textPrimary,
      ),
    );
  }
}

/// Expandable dropdown selector for filters.
class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.value,
    required this.isOpen,
    required this.options,
    required this.onTap,
    required this.onSelect,
    this.hintStyle = false,
  });

  final String value;
  final bool isOpen;
  final List<String> options;
  final VoidCallback onTap;
  final ValueChanged<String> onSelect;
  final bool hintStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header row
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: WsColors.card,
              borderRadius: isOpen
                  ? BorderRadius.vertical(top: Radius.circular(16.r))
                  : BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: hintStyle
                          ? WsColors.textMuted
                          : WsColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: WsColors.textSecondary,
                  size: 22.r,
                ),
              ],
            ),
          ),
        ),

        // Expanded options
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 220),
          crossFadeState:
              isOpen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox.shrink(),
          secondChild: Container(
            decoration: BoxDecoration(
              color: WsColors.surface,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(16.r)),
              border: Border.all(color: WsColors.divider),
            ),
            child: Column(
              children: options.map((opt) {
                final isSelected = opt == value;
                return GestureDetector(
                  onTap: () => onSelect(opt),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? WsColors.card
                          : Colors.transparent,
                    ),
                    child: Text(
                      opt,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: isSelected
                            ? WsColors.textPrimary
                            : WsColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _ExperienceStepper extends StatelessWidget {
  const _ExperienceStepper({
    required this.years,
    required this.onIncrement,
    required this.onDecrement,
  });
  final int years;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: WsColors.card,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          if (years > 0)
            GestureDetector(
              onTap: onDecrement,
              child: Icon(Icons.remove, color: WsColors.textSecondary, size: 20.r),
            ),
          if (years > 0) SizedBox(width: 8.w),
          Text(
            '$years Year${years == 1 ? '' : 's'}',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: WsColors.textPrimary,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onIncrement,
            child: Icon(Icons.add, color: WsColors.textPrimary, size: 22.r),
          ),
        ],
      ),
    );
  }
}
