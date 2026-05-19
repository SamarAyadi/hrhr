import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Country model + data
// ─────────────────────────────────────────────────────────────────────────────

class Country {
  const Country({
    required this.name,
    required this.flag,
    required this.dialCode,
  });
  final String name;
  final String flag;
  final String dialCode;
}

const List<Country> kCountries = [
  Country(name: 'United States', flag: '🇺🇸', dialCode: '+1'),
  Country(name: 'United Kingdom', flag: '🇬🇧', dialCode: '+44'),
  Country(name: 'United Arab Emirates', flag: '🇦🇪', dialCode: '+971'),
  Country(name: 'Saudi Arabia', flag: '🇸🇦', dialCode: '+966'),
  Country(name: 'Qatar', flag: '🇶🇦', dialCode: '+974'),
  Country(name: 'Kuwait', flag: '🇰🇼', dialCode: '+965'),
  Country(name: 'Bahrain', flag: '🇧🇭', dialCode: '+973'),
  Country(name: 'Oman', flag: '🇴🇲', dialCode: '+968'),
  Country(name: 'Egypt', flag: '🇪🇬', dialCode: '+20'),
  Country(name: 'Jordan', flag: '🇯🇴', dialCode: '+962'),
  Country(name: 'Lebanon', flag: '🇱🇧', dialCode: '+961'),
  Country(name: 'Syria', flag: '🇸🇾', dialCode: '+963'),
  Country(name: 'Iraq', flag: '🇮🇶', dialCode: '+964'),
  Country(name: 'Palestine', flag: '🇵🇸', dialCode: '+970'),
  Country(name: 'Yemen', flag: '🇾🇪', dialCode: '+967'),
  Country(name: 'Libya', flag: '🇱🇾', dialCode: '+218'),
  Country(name: 'Tunisia', flag: '🇹🇳', dialCode: '+216'),
  Country(name: 'Algeria', flag: '🇩🇿', dialCode: '+213'),
  Country(name: 'Morocco', flag: '🇲🇦', dialCode: '+212'),
  Country(name: 'Sudan', flag: '🇸🇩', dialCode: '+249'),
  Country(name: 'Turkey', flag: '🇹🇷', dialCode: '+90'),
  Country(name: 'India', flag: '🇮🇳', dialCode: '+91'),
  Country(name: 'Pakistan', flag: '🇵🇰', dialCode: '+92'),
  Country(name: 'Bangladesh', flag: '🇧🇩', dialCode: '+880'),
  Country(name: 'Germany', flag: '🇩🇪', dialCode: '+49'),
  Country(name: 'France', flag: '🇫🇷', dialCode: '+33'),
  Country(name: 'Canada', flag: '🇨🇦', dialCode: '+1'),
  Country(name: 'Australia', flag: '🇦🇺', dialCode: '+61'),
];

// ─────────────────────────────────────────────────────────────────────────────
// PhonePillField
// ─────────────────────────────────────────────────────────────────────────────

/// Unified pill-shaped phone input: [flag ▾ | +XX | number...].
///
/// Matches the Figma design used on Login, Forgot Password, and Register.
/// The [controller] and optional [focusNode] are owned by the caller.
class PhonePillField extends StatefulWidget {
  const PhonePillField({
    super.key,
    required this.controller,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.validator,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  State<PhonePillField> createState() => _PhonePillFieldState();
}

class _PhonePillFieldState extends State<PhonePillField> {
  Country _selected = kCountries.first;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode?.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(PhonePillField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode?.removeListener(_onFocusChange);
      widget.focusNode?.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = widget.focusNode?.hasFocus ?? false);
  }

  void _openPicker() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<Country>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => CountryPickerSheet(
        countries: kCountries,
        selected: _selected,
      ),
    ).then((c) {
      if (c != null && mounted) setState(() => _selected = c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final FormFieldValidator<String> effectiveValidator =
        widget.validator ??
            (v) {
              if (v == null || v.trim().isEmpty) return 'Phone number is required';
              if (v.trim().length < 7) return 'Enter a valid phone number';
              return null;
            };

    return FormField<String>(
      validator: (_) => effectiveValidator(widget.controller.text),
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 52.h,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(AppSpacing.radiusFull),
                border: Border.all(
                  color: field.hasError
                      ? AppColors.error
                      : _focused
                          ? AppColors.gradientMid
                          : AppColors.border,
                  width: _focused || field.hasError ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  // ── Country selector ────────────────────────────────
                  GestureDetector(
                    onTap: _openPicker,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selected.flag,
                            style: TextStyle(fontSize: 18.sp),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16.r,
                            color: AppColors.hintText,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // ── Vertical divider ────────────────────────────────
                  Container(
                    width: 1,
                    height: 24.h,
                    color: AppColors.border,
                  ),
                  // ── Dial code ───────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Text(
                      _selected.dialCode,
                      style: AppTypography.bodyMd
                          .copyWith(color: AppColors.heading),
                    ),
                  ),
                  // ── Phone number input ──────────────────────────────
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: widget.focusNode,
                      keyboardType: TextInputType.phone,
                      textInputAction: widget.textInputAction,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (v) {
                        field.didChange(v);
                      },
                      onSubmitted: widget.onSubmitted,
                      style: AppTypography.bodyMd
                          .copyWith(color: AppColors.heading),
                      decoration: InputDecoration(
                        hintText: 'XXX XXX XX XX',
                        hintStyle: AppTypography.bodyMd
                            .copyWith(color: AppColors.hintText),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                ],
              ),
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CountryPickerSheet
// ─────────────────────────────────────────────────────────────────────────────

class CountryPickerSheet extends StatefulWidget {
  const CountryPickerSheet({
    super.key,
    required this.countries,
    required this.selected,
  });
  final List<Country> countries;
  final Country selected;

  @override
  State<CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<CountryPickerSheet> {
  late List<Country> _filtered;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.countries;
    _search.addListener(() {
      final q = _search.text.toLowerCase();
      setState(() {
        _filtered = widget.countries
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.dialCode.contains(q))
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
      initialChildSize: 0.60,
      minChildSize: 0.40,
      maxChildSize: 0.90,
      expand: false,
      builder: (_, sc) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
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
                child: Text('Select Country',
                    style: AppTypography.h4),
              ),
              SizedBox(height: AppSpacing.md),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: TextField(
                  controller: _search,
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
                    final c = _filtered[i];
                    final isSel = c.name == widget.selected.name;
                    return ListTile(
                      onTap: () => Navigator.of(context).pop(c),
                      leading: Text(c.flag,
                          style: TextStyle(fontSize: 22.sp)),
                      title:
                          Text(c.name, style: AppTypography.bodyMd),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(c.dialCode,
                              style: AppTypography.labelLg.copyWith(
                                  color: AppColors.hintText)),
                          if (isSel) ...[
                            SizedBox(width: 8.w),
                            Icon(Icons.check_circle_rounded,
                                color: AppColors.gradientMid,
                                size: 18.r),
                          ],
                        ],
                      ),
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
