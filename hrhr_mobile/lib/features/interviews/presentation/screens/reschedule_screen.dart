import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../data/models/interview_model.dart';
import '../cubit/interviews_cubit.dart';
import '../cubit/interviews_state.dart';
import '../widgets/company_logo_widget.dart';
import '../widgets/date_picker_modal.dart';

class RescheduleScreen extends StatefulWidget {
  const RescheduleScreen({super.key, required this.interviewId});

  final String interviewId;

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  DateTime? _selectedDate;
  int _selectedHour = 12;
  bool _isAm = true;
  bool _isSending = false;

  String get _selectedDateText {
    if (_selectedDate == null) return 'dd/mm/yyyy';
    final d = _selectedDate!;
    return '${_pad(d.day)}/${_pad(d.month)}/${d.year}';
  }

  String get _selectedTimeText {
    final h = _selectedHour == 0 ? 12 : _selectedHour;
    final nextH = (h % 12) + 1;
    final period = _isAm ? 'AM' : 'PM';
    final nextPeriod =
        (h == 11 && _isAm) || (h == 12 && !_isAm) ? (_isAm ? 'PM' : 'AM') : period;
    return '${_pad(h)}:00 to ${_pad(nextH == 13 ? 1 : nextH)}:00 $nextPeriod';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final picked = await showDatePickerModal(
      context,
      initialDate: _selectedDate ?? DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _send(InterviewModel interview) async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a date.',
            style: GoogleFonts.poppins(fontSize: 13.sp),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    final h = _selectedHour == 0 ? 12 : _selectedHour;
    final period = _isAm ? 'AM' : 'PM';
    final timeStr = '${_pad(h)}:00 $period';

    await context
        .read<InterviewsCubit>()
        .reschedule(interview.id, _selectedDate!, timeStr);

    if (!mounted) return;
    setState(() => _isSending = false);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InterviewsCubit, InterviewsState>(
      builder: (context, state) {
        if (state is! InterviewsLoaded) return const SizedBox.shrink();
        final interview = state.findById(widget.interviewId);
        if (interview == null) return const SizedBox.shrink();

        final top = MediaQuery.paddingOf(context).top;
        final bottom = MediaQuery.paddingOf(context).bottom;
        final cs = Theme.of(context).colorScheme;
        final isDark = cs.brightness == Brightness.dark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: cs.surface,
            body: CustomScrollView(
              slivers: [
                // ── App bar ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        EdgeInsets.fromLTRB(16.w, top + 14.h, 16.w, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 42.r,
                            height: 42.r,
                            decoration: BoxDecoration(
                              color: cs.surface,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16.r,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reschedule',
                              style: GoogleFonts.poppins(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              'Select a new time for your interview',
                              style: GoogleFonts.poppins(
                                fontSize: 11.sp,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                      16.w, 20.h, 16.w, bottom + 16.h),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // ── Company mini card ──────────────────────────
                      _MiniCompanyCard(interview: interview),
                      SizedBox(height: 20.h),

                      // ── Select New Date ────────────────────────────
                      Text(
                        'Select New Date',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: _pickDate,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          height: 50.h,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: cs.outline),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedDateText,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.sp,
                                    color: _selectedDate != null
                                        ? cs.onSurface
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 18.r,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // ── Pick New Time ──────────────────────────────
                      Text(
                        'Pick New Time',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // Time display label
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: cs.outline),
                        ),
                        child: Center(
                          child: Text(
                            _selectedTimeText,
                            style: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),

                      // Drum scroll time picker
                      _TimePicker(
                        selectedHour: _selectedHour,
                        isAm: _isAm,
                        onHourChanged: (h) =>
                            setState(() => _selectedHour = h),
                        onAmPmChanged: (am) =>
                            setState(() => _isAm = am),
                      ),
                      SizedBox(height: 28.h),

                      // ── Buttons ────────────────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  Navigator.of(context).maybePop(),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                height: 52.h,
                                decoration: BoxDecoration(
                                  color: cs.surface,
                                  borderRadius:
                                      BorderRadius.circular(50.r),
                                  border: Border.all(color: cs.outline),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Cancel',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.gradientMid,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            flex: 2,
                            child: GestureDetector(
                              onTap: _isSending
                                  ? null
                                  : () => _send(interview),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                height: 52.h,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius:
                                      BorderRadius.circular(50.r),
                                ),
                                alignment: Alignment.center,
                                child: _isSending
                                    ? SizedBox(
                                        width: 20.r,
                                        height: 20.r,
                                        child:
                                            const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation(
                                                  Colors.white),
                                        ),
                                      )
                                    : Text(
                                        'Send Request',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Mini company card (top of reschedule screen) ──────────────────────────────

class _MiniCompanyCard extends StatelessWidget {
  const _MiniCompanyCard({required this.interview});
  final InterviewModel interview;

  static String _shortMonth(int m) {
    const n = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return n[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Gradient header
          Container(
            padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 14.h),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(16.r)),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFECE4FF), Color(0xFFE4ECFF)],
              ),
            ),
            child: Row(
              children: [
                CompanyLogoWidget(
                  companyId: interview.companyId,
                  companyName: interview.companyName,
                  size: 44,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        interview.companyName,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A3E),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Rate ${interview.rating.toStringAsFixed(1)}',
                            style: GoogleFonts.poppins(
                              fontSize: 11.sp,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Icon(Icons.star_rounded,
                              size: 12.r,
                              color: const Color(0xFFF59F00)),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 9.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D2D5E),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${interview.interviewDate.day}',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _shortMonth(interview.interviewDate.month),
                        style: GoogleFonts.poppins(
                          fontSize: 8.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Time row
          Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              children: [
                Container(
                  width: 30.r,
                  height: 30.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEBF6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.access_time_rounded,
                      size: 15.r, color: AppColors.gradientMid),
                ),
                SizedBox(width: 10.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time',
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                    Text(
                      interview.timeDisplay,
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Drum scroll time picker ───────────────────────────────────────────────────

class _TimePicker extends StatefulWidget {
  const _TimePicker({
    required this.selectedHour,
    required this.isAm,
    required this.onHourChanged,
    required this.onAmPmChanged,
  });

  final int selectedHour;
  final bool isAm;
  final void Function(int) onHourChanged;
  final void Function(bool) onAmPmChanged;

  @override
  State<_TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<_TimePicker> {
  late FixedExtentScrollController _hourCtrl;

  @override
  void initState() {
    super.initState();
    _hourCtrl = FixedExtentScrollController(
        initialItem: widget.selectedHour % 12);
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        children: [
          // Hour drum
          Expanded(
            flex: 3,
            child: ListWheelScrollView.useDelegate(
              controller: _hourCtrl,
              itemExtent: 44.h,
              perspective: 0.003,
              diameterRatio: 1.6,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (i) =>
                  widget.onHourChanged(i % 12),
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: 12,
                builder: (ctx, i) {
                  final h = i == 0 ? 12 : i;
                  final isSelected = i == widget.selectedHour % 12;
                  return Center(
                    child: Text(
                      '${_pad(h)} : 00',
                      style: GoogleFonts.poppins(
                        fontSize: isSelected ? 18.sp : 14.sp,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isSelected
                            ? cs.onSurface
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // AM/PM selector
          Container(
            width: 64.w,
            margin: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1C2434)
                  : const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onAmPmChanged(true),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Text(
                        'AM',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          fontWeight: widget.isAm
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: widget.isAm
                              ? AppColors.gradientMid
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                    height: 1, color: cs.outline),
                Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onAmPmChanged(false),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Text(
                        'PM',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          fontWeight: !widget.isAm
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: !widget.isAm
                              ? AppColors.gradientMid
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
