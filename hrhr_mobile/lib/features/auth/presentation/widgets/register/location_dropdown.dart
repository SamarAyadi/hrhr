import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/constants/app_typography.dart';
import 'experience_dropdown.dart' show PillSelector;

/// Searchable location (country) pill dropdown.
/// Opens a bottom sheet with a searchable list of countries.
class LocationDropdown extends StatelessWidget {
  const LocationDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final FormFieldValidator<String?>? validator;

  static const List<String> _locations = [
    'Afghanistan', 'Algeria', 'Australia', 'Austria', 'Bahrain', 'Bangladesh',
    'Belgium', 'Brazil', 'Canada', 'China', 'Denmark', 'Egypt', 'Finland',
    'France', 'Germany', 'Ghana', 'Greece', 'India', 'Indonesia', 'Iraq',
    'Ireland', 'Italy', 'Japan', 'Jordan', 'Kenya', 'Kuwait', 'Lebanon',
    'Libya', 'Malaysia', 'Mauritania', 'Morocco', 'Netherlands', 'New Zealand',
    'Nigeria', 'Norway', 'Oman', 'Pakistan', 'Palestine', 'Philippines',
    'Poland', 'Portugal', 'Qatar', 'Romania', 'Russia', 'Saudi Arabia',
    'Singapore', 'South Africa', 'South Korea', 'Spain', 'Sudan', 'Sweden',
    'Switzerland', 'Syria', 'Tunisia', 'Turkey', 'United Arab Emirates',
    'United Kingdom', 'United States', 'Yemen',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: AppTypography.labelLg
              .copyWith(color: AppColors.hintText),
        ),
        SizedBox(height: AppSpacing.xs),
        FormField<String>(
          initialValue: value,
          validator: validator ??
              (v) {
                if (v == null || v.isEmpty) return 'Location is required';
                return null;
              },
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PillSelector(
                  hasError: field.hasError,
                  onTap: () => _open(context, field),
                  child: value != null
                      ? Text(
                          value!,
                          style: AppTypography.bodyMd
                              .copyWith(color: AppColors.heading),
                        )
                      : const SizedBox.shrink(),
                ),
                if (field.hasError) ...[
                  SizedBox(height: 4.h),
                  Padding(
                    padding: EdgeInsets.only(left: 14.w),
                    child: Text(
                      field.errorText!,
                      style: AppTypography.labelSm
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  void _open(BuildContext context, FormFieldState<String> field) {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _LocationSheet(
        locations: _locations,
        selected: value,
      ),
    ).then((loc) {
      if (loc != null) {
        onChanged(loc);
        field.didChange(loc);
      }
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _LocationSheet extends StatefulWidget {
  const _LocationSheet({
    required this.locations,
    required this.selected,
  });
  final List<String> locations;
  final String? selected;

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  late List<String> _filtered;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.locations;
    _search.addListener(() {
      final q = _search.text.toLowerCase();
      setState(() {
        _filtered = widget.locations
            .where((l) => l.toLowerCase().contains(q))
            .toList();
      });
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.40,
      maxChildSize: 0.90,
      expand: false,
      builder: (_, sc) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.symmetric(vertical: 12.h),
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child:
                    Text('Select Location', style: AppTypography.h4),
              ),
              SizedBox(height: AppSpacing.md),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: TextField(
                  controller: _search,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search country...',
                    prefixIcon: Icon(Icons.search, size: 20.r),
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w, vertical: 12.h),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              const Divider(color: AppColors.border),
              Expanded(
                child: ListView.builder(
                  controller: sc,
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) {
                    final loc = _filtered[i];
                    final isSel = loc == widget.selected;
                    return ListTile(
                      onTap: () => Navigator.of(context).pop(loc),
                      title: Text(
                        loc,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: isSel ? FontWeight.w600 : null,
                          color: isSel
                              ? AppColors.gradientMid
                              : AppColors.heading,
                        ),
                      ),
                      trailing: isSel
                          ? Icon(Icons.check_circle_rounded,
                              color: AppColors.gradientMid, size: 18.r)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
