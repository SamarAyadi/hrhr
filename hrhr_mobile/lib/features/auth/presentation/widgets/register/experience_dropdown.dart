import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/constants/app_typography.dart';

/// Pill-shaped years-of-experience selector.
/// Opens a modal bottom sheet with values 0 – 20+.
class ExperienceDropdown extends StatelessWidget {
  const ExperienceDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final FormFieldValidator<int?>? validator;

  static const List<String> _labels = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
    '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20+',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Years Of Experience',
          style: AppTypography.labelLg
              .copyWith(color: AppColors.hintText),
        ),
        SizedBox(height: AppSpacing.xs),
        FormField<int>(
          initialValue: value,
          validator: validator ??
              (v) {
                if (v == null) return 'Years of experience is required';
                return null;
              },
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PillSelector(
                  hasError: field.hasError,
                  onTap: () => _open(context, field),
                  child: value != null
                      ? Text(
                          _labels[value!.clamp(0, _labels.length - 1)],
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

  void _open(BuildContext context, FormFieldState<int> field) {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ExperienceSheet(
        labels: _labels,
        selectedIndex: value,
      ),
    ).then((idx) {
      if (idx != null) {
        onChanged(idx);
        field.didChange(idx);
      }
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ExperienceSheet extends StatelessWidget {
  const _ExperienceSheet({
    required this.labels,
    required this.selectedIndex,
  });
  final List<String> labels;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.80,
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
                child: Text('Years of Experience',
                    style: AppTypography.h4),
              ),
              SizedBox(height: AppSpacing.sm),
              const Divider(color: AppColors.border),
              Expanded(
                child: ListView.builder(
                  controller: sc,
                  itemCount: labels.length,
                  itemBuilder: (_, i) {
                    final isSel = i == selectedIndex;
                    return ListTile(
                      onTap: () => Navigator.of(context).pop(i),
                      title: Text(
                        '${labels[i]} year${i == 1 ? '' : 's'}',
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

// ─────────────────────────────────────────────────────────────────────────────
// Shared pill selector shell (used by Experience + Location dropdowns)
// ─────────────────────────────────────────────────────────────────────────────

class _PillSelector extends StatelessWidget {
  const _PillSelector({
    required this.onTap,
    required this.child,
    this.hasError = false,
  });
  final VoidCallback onTap;
  final Widget child;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(
            color: hasError ? AppColors.error : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: child),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20.r,
              color: AppColors.hintText,
            ),
          ],
        ),
      ),
    );
  }
}

/// Re-exported so [LocationDropdown] can reuse the same pill shell.
class PillSelector extends StatelessWidget {
  const PillSelector({
    super.key,
    required this.onTap,
    required this.child,
    this.hasError = false,
  });
  final VoidCallback onTap;
  final Widget child;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return _PillSelector(onTap: onTap, child: child, hasError: hasError);
  }
}
