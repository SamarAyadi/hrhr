import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// A label + value row with a colored icon circle — used in detail screen
/// for Date, Time, Location, Meeting type etc.
class ScheduleInfoTile extends StatelessWidget {
  const ScheduleInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconBg = const Color(0xFFEEEBF6),
    this.iconColor = const Color(0xFF5334FE),
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18.r, color: iconColor),
        ),
        SizedBox(width: 12.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: const Color(0xFF9CA3AF),
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A3E),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Compact two-column info row for the interview card (Time | Location).
class CardInfoRow extends StatelessWidget {
  const CardInfoRow({
    super.key,
    required this.time,
    required this.location,
  });

  final String time;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CardInfo(
          icon: Icons.access_time_rounded,
          label: 'Time',
          value: time,
          iconBg: const Color(0xFFEEEBF6),
          iconColor: const Color(0xFF5334FE),
        ),
        SizedBox(width: 24.w),
        _CardInfo(
          icon: Icons.location_on_outlined,
          label: 'Location',
          value: location,
          iconBg: const Color(0xFFEEF0FF),
          iconColor: const Color(0xFF5334FE),
        ),
      ],
    );
  }
}

class _CardInfo extends StatelessWidget {
  const _CardInfo({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconBg,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30.r,
          height: 30.r,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15.r, color: iconColor),
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                color: const Color(0xFF9CA3AF),
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A3E),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
