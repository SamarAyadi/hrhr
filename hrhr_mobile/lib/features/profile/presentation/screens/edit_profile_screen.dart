import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/profile_models.dart';
import '../bloc/profile_bloc.dart';
import '../profile_colors.dart';
import '../widgets/profile_avatar.dart';

/// Edit Profile screen — avatar picker + all editable fields.
/// Receives a [ProfileBloc] from the parent route.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _positionCtrl;
  late final TextEditingController _aboutCtrl;

  String? _selectedCountry;
  String? _selectedCity;
  String? _selectedStatus;

  bool _initialized = false;

  final _statusOptions = [
    'Available',
    'Open to work',
    'Busy',
    'Not available',
  ];

  final _countryOptions = [
    'United States',
    'Syria',
    'United Kingdom',
    'Canada',
    'Germany',
    'France',
    'Australia',
  ];

  final _cityOptions = {
    'United States': ['San Francisco', 'New York', 'Austin', 'Seattle'],
    'Syria': ['Aleppo', 'Damascus', 'Homs', 'Latakia'],
    'United Kingdom': ['London', 'Manchester', 'Edinburgh'],
    'Canada': ['Toronto', 'Vancouver', 'Montreal'],
    'Germany': ['Berlin', 'Munich', 'Hamburg'],
    'France': ['Paris', 'Lyon', 'Marseille'],
    'Australia': ['Sydney', 'Melbourne', 'Brisbane'],
  };

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _positionCtrl = TextEditingController();
    _aboutCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _positionCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  void _initFromProfile(ProfileModel profile) {
    if (_initialized) return;
    _initialized = true;
    _nameCtrl.text = profile.fullName;
    _positionCtrl.text = profile.role;
    _aboutCtrl.text = profile.about ?? '';
    _selectedCountry = profile.country;
    _selectedCity = profile.city;
    _selectedStatus = _inferStatus(profile);
  }

  String _inferStatus(ProfileModel profile) {
    if (!profile.isAvailable) {
      final label = profile.statusLabel.toLowerCase();
      if (label.contains('busy')) return 'Busy';
      return 'Not available';
    }
    final label = profile.statusLabel.toLowerCase();
    if (label.contains('open')) return 'Open to work';
    return 'Available';
  }

  void _save(BuildContext context, ProfileModel current) {
    final cities = _selectedCountry != null
        ? (_cityOptions[_selectedCountry!] ?? [])
        : <String>[];
    final city = _selectedCity != null && cities.contains(_selectedCity)
        ? _selectedCity
        : (cities.isNotEmpty ? cities.first : _selectedCity);

    final updated = current.copyWith(
      fullName: _nameCtrl.text.trim(),
      role: _positionCtrl.text.trim(),
      about: _aboutCtrl.text.trim(),
      country: _selectedCountry,
      city: city,
      isAvailable: _selectedStatus == 'Available' ||
          _selectedStatus == 'Open to work',
      statusLabel: _selectedStatus == 'Available'
          ? 'Available to hire'
          : _selectedStatus ?? 'Available to hire',
    );
    context.read<ProfileBloc>().add(ProfileUpdateSaved(updated));
    // Do NOT pop here — the BlocConsumer listener pops after saveSuccess is
    // emitted, ensuring the bloc completes its async work before disposal.
  }

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: pc.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: pc.bg,
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileLoaded && state.saveSuccess) {
              Navigator.of(context).maybePop();
            }
          },
          builder: (context, state) {
            if (state is ProfileLoaded) {
              _initFromProfile(state.profile);
              return _EditBody(
                pc: pc,
                profile: state.profile,
                nameCtrl: _nameCtrl,
                positionCtrl: _positionCtrl,
                aboutCtrl: _aboutCtrl,
                selectedCountry: _selectedCountry,
                selectedCity: _selectedCity,
                selectedStatus: _selectedStatus,
                statusOptions: _statusOptions,
                countryOptions: _countryOptions,
                cityOptions: _cityOptions,
                isSaving: state.isSaving,
                onCountryChanged: (v) => setState(() {
                  _selectedCountry = v;
                  _selectedCity = null;
                }),
                onCityChanged: (v) => setState(() => _selectedCity = v),
                onStatusChanged: (v) => setState(() => _selectedStatus = v),
                onSave: () => _save(context, state.profile),
              );
            }
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(AppColors.gradientMid),
                strokeWidth: 2.5,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EditBody extends StatelessWidget {
  const _EditBody({
    required this.pc,
    required this.profile,
    required this.nameCtrl,
    required this.positionCtrl,
    required this.aboutCtrl,
    required this.selectedCountry,
    required this.selectedCity,
    required this.selectedStatus,
    required this.statusOptions,
    required this.countryOptions,
    required this.cityOptions,
    required this.isSaving,
    required this.onCountryChanged,
    required this.onCityChanged,
    required this.onStatusChanged,
    required this.onSave,
  });

  final ProfileColors pc;
  final ProfileModel profile;
  final TextEditingController nameCtrl;
  final TextEditingController positionCtrl;
  final TextEditingController aboutCtrl;
  final String? selectedCountry;
  final String? selectedCity;
  final String? selectedStatus;
  final List<String> statusOptions;
  final List<String> countryOptions;
  final Map<String, List<String>> cityOptions;
  final bool isSaving;
  final void Function(String?) onCountryChanged;
  final void Function(String?) onCityChanged;
  final void Function(String?) onStatusChanged;
  final VoidCallback onSave;

  List<String> get _currentCities =>
      selectedCountry != null ? (cityOptions[selectedCountry!] ?? []) : [];

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        // ── App bar ─────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, top + 16.h, 16.w, 0),
            child: Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pc.isDark
                          ? Colors.white10
                          : Colors.white,
                      border: Border.all(color: pc.border),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16.r,
                      color: pc.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  'Edit Profile',
                  style: GoogleFonts.poppins(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: pc.textPrimary,
                  ),
                ),
                const Spacer(),
                if (isSaving)
                  SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation(AppColors.gradientMid),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // ── Avatar ──────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Center(
              child: ProfileAvatar(
                avatarUrl: profile.avatarUrl,
                fullName: profile.fullName,
                size: 100.r,
                showCameraOverlay: true,
                onTap: () {},
              ),
            ),
          ),
        ),

        // ── Form fields ──────────────────────────────────────────────────
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottom + 40.h),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Name
              _FieldLabel('Name', pc: pc),
              SizedBox(height: 6.h),
              _EditField(controller: nameCtrl, hint: 'Mark Martinez', pc: pc),
              SizedBox(height: 16.h),

              // Position
              _FieldLabel('Position', pc: pc),
              SizedBox(height: 6.h),
              _EditField(
                  controller: positionCtrl,
                  hint: 'Software Engineer',
                  pc: pc),
              SizedBox(height: 16.h),

              // Availability (country + city)
              _FieldLabel('Availability', pc: pc),
              SizedBox(height: 6.h),
              Row(
                children: [
                  Expanded(
                    child: _DropdownField(
                      value: selectedCountry,
                      hint: 'Country',
                      options: countryOptions,
                      pc: pc,
                      onChanged: onCountryChanged,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _DropdownField(
                      value: _currentCities.contains(selectedCity)
                          ? selectedCity
                          : null,
                      hint: 'City',
                      options: _currentCities,
                      pc: pc,
                      onChanged: onCityChanged,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              // Status
              _FieldLabel('Status', pc: pc),
              SizedBox(height: 6.h),
              _StatusDropdown(
                value: selectedStatus,
                options: statusOptions,
                pc: pc,
                onChanged: onStatusChanged,
              ),
              SizedBox(height: 16.h),

              // About
              _FieldLabel('About', pc: pc),
              SizedBox(height: 6.h),
              _EditField(
                controller: aboutCtrl,
                hint: 'Tell us about yourself...',
                pc: pc,
                maxLines: 5,
              ),
              SizedBox(height: 32.h),

              // Save button
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isSaving ? null : onSave,
                child: Container(
                  height: 52.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Text(
                    isSaving ? 'Saving…' : 'Save Changes',
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

// ── Form helpers ──────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {required this.pc});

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

class _EditField extends StatelessWidget {
  const _EditField({
    required this.controller,
    required this.hint,
    required this.pc,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final ProfileColors pc;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      cursorColor: AppColors.gradientMid,
      style: GoogleFonts.poppins(
        fontSize: 13.sp,
        color: pc.textSecondary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          fontSize: 13.sp,
          color: pc.textMuted,
        ),
        filled: true,
        fillColor: pc.isDark ? pc.inputBg : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(maxLines > 1 ? 16.r : 50.r),
          borderSide: BorderSide(color: AppColors.gradientMid, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: maxLines > 1 ? 14.h : 0,
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.hint,
    required this.options,
    required this.pc,
    required this.onChanged,
  });

  final String? value;
  final String hint;
  final List<String> options;
  final ProfileColors pc;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: pc.isDark ? pc.inputBg : Colors.white,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(value) ? value : null,
          isExpanded: true,
          hint: Text(
            hint,
            style: GoogleFonts.poppins(
                fontSize: 13.sp, color: pc.textMuted),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: pc.textSecondary,
            size: 18.r,
          ),
          style: GoogleFonts.poppins(
              fontSize: 13.sp, color: pc.textPrimary),
          dropdownColor: pc.card,
          onChanged: options.isEmpty ? null : onChanged,
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
        ),
      ),
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  const _StatusDropdown({
    required this.value,
    required this.options,
    required this.pc,
    required this.onChanged,
  });

  final String? value;
  final List<String> options;
  final ProfileColors pc;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: pc.isDark ? 0.1 : 0.08),
        borderRadius: BorderRadius.circular(50.r),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(value) ? value : null,
          isExpanded: true,
          hint: Text(
            'Select status',
            style: GoogleFonts.poppins(
                fontSize: 13.sp, color: pc.textMuted),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: pc.textSecondary,
            size: 18.r,
          ),
          style: GoogleFonts.poppins(
            fontSize: 13.sp,
            color: AppColors.success,
            fontWeight: FontWeight.w500,
          ),
          dropdownColor: pc.card,
          onChanged: onChanged,
          selectedItemBuilder: (context) => options.map((o) {
            return Row(
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    o,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
        ),
      ),
    );
  }
}
