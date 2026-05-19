import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

/// Shows a custom date-picker modal matching the Figma "Pick Date" design.
/// Returns the selected [DateTime] or null if cancelled.
Future<DateTime?> showDatePickerModal(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showDialog<DateTime>(
    context: context,
    barrierColor: Colors.black45,
    builder: (_) => _DatePickerModal(initialDate: initialDate ?? DateTime.now()),
  );
}

class _DatePickerModal extends StatefulWidget {
  const _DatePickerModal({required this.initialDate});
  final DateTime initialDate;

  @override
  State<_DatePickerModal> createState() => _DatePickerModalState();
}

class _DatePickerModalState extends State<_DatePickerModal> {
  late DateTime _selected;
  late DateTime _viewMonth;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _viewMonth = DateTime(_selected.year, _selected.month);
  }

  void _prevMonth() {
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1);
    });
  }

  String _monthName(int m) {
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[m - 1];
  }

  String _selectedLabel() {
    return '${_selected.day}  ${_monthName(_selected.month)}  ${_selected.year}';
  }

  List<Widget> _buildDayCells() {
    final firstDay = DateTime(_viewMonth.year, _viewMonth.month, 1);
    // weekday: 1=Mon … 7=Sun → offset so Mon=0
    final offset = (firstDay.weekday - 1) % 7;
    final daysInMonth =
        DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final prevMonthDays =
        DateTime(_viewMonth.year, _viewMonth.month, 0).day;
    final cells = <Widget>[];

    // Leading days from previous month
    for (int i = offset - 1; i >= 0; i--) {
      cells.add(_DayCell(
        day: prevMonthDays - i,
        isCurrentMonth: false,
        isSelected: false,
        onTap: null,
      ));
    }

    // Days of current month
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_viewMonth.year, _viewMonth.month, d);
      final isSelected = date.year == _selected.year &&
          date.month == _selected.month &&
          date.day == _selected.day;
      final isPast = date.isBefore(todayOnly);
      cells.add(_DayCell(
        day: d,
        isCurrentMonth: true,
        isSelected: isSelected,
        isDisabled: isPast,
        onTap: isPast ? null : () => setState(() => _selected = date),
      ));
    }

    // Trailing days from next month
    final remaining = (7 - cells.length % 7) % 7;
    for (int d = 1; d <= remaining; d++) {
      cells.add(_DayCell(
        day: d,
        isCurrentMonth: false,
        isSelected: false,
        onTap: null,
      ));
    }

    return cells;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 20.h),
            Text(
              'Pick Date',
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A3E),
              ),
            ),
            SizedBox(height: 14.h),

            // Selected date display
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20.w),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(50.r),
              ),
              child: Center(
                child: Text(
                  _selectedLabel(),
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A3E),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Month nav
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _prevMonth,
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      size: 22.r,
                      color: const Color(0xFF1A1A3E),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '${_monthName(_viewMonth.month)} ${_viewMonth.year}',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A3E),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _nextMonth,
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 22.r,
                      color: const Color(0xFF1A1A3E),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // Divider
            Divider(
              height: 1,
              color: const Color(0xFFE4E7EC),
              indent: 20.w,
              endIndent: 20.w,
            ),
            SizedBox(height: 10.h),

            // Day-of-week headers
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']
                    .map(
                      (d) => SizedBox(
                        width: 36.r,
                        child: Center(
                          child: Text(
                            d,
                            style: GoogleFonts.poppins(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 6.h),

            // Calendar grid
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: _buildDayCells(),
              ),
            ),
            SizedBox(height: 16.h),

            // Cancel / OK
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(null),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(50.r),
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
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(_selected),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(50.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'OK',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.onTap,
    this.isDisabled = false,
  });

  final int day;
  final bool isCurrentMonth;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (!isCurrentMonth || isDisabled) {
      textColor = const Color(0xFFCBD5E1);
    } else {
      textColor = const Color(0xFF1A1A3E);
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: isSelected
            ? Container(
                width: 34.r,
                height: 34.r,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            : Text(
                '$day',
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
      ),
    );
  }
}
