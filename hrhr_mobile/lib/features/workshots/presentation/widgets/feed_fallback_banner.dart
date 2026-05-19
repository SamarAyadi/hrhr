import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/feed_bloc.dart';
import '../ws_colors.dart';

/// Thin banner shown at the top of the feed (below the glass bar) when
/// the app is displaying mock / fallback data instead of live API data.
///
/// Only visible in development. In production the API should always respond,
/// so the banner should never appear for real users.
class FeedFallbackBanner extends StatelessWidget {
  const FeedFallbackBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<FeedBloc>().add(const FeedLoadRequested()),
      child: Container(
        width: double.infinity,
        color: const Color(0xFFD97706).withValues(alpha: 0.92), // amber
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              color: Colors.white,
              size: 14.r,
            ),
            SizedBox(width: 6.w),
            Text(
              'Offline demo — tap to retry',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
