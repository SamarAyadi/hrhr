import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/profile_models.dart';
import '../profile_colors.dart';

/// Three-stat row shown in the profile header (Followers/Following/View, etc.)
/// Dividers appear between each stat cell.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    required this.stat1,
    required this.stat2,
    required this.stat3,
    this.onStat1Tap,
    this.onStat2Tap,
    this.onStat3Tap,
  });

  final ProfileStat stat1;
  final ProfileStat stat2;
  final ProfileStat stat3;
  final VoidCallback? onStat1Tap;
  final VoidCallback? onStat2Tap;
  final VoidCallback? onStat3Tap;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return Row(
      children: [
        Expanded(child: _StatCell(stat: stat1, onTap: onStat1Tap)),
        _Divider(pc: pc),
        Expanded(child: _StatCell(stat: stat2, onTap: onStat2Tap)),
        _Divider(pc: pc),
        Expanded(child: _StatCell(stat: stat3, onTap: onStat3Tap)),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat, this.onTap});

  final ProfileStat stat;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pc = ProfileColors.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 48.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              stat.value,
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: pc.textPrimary,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              stat.label,
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                color: pc.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.pc});

  final ProfileColors pc;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32.h,
      color: pc.divider,
    );
  }
}
