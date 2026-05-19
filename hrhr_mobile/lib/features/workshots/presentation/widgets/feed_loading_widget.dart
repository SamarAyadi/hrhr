import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ws_colors.dart';

/// Full-screen loading widget shown during the first-page fetch.
/// Keeps the dark feed background so there's no jarring flash.
class FeedLoadingWidget extends StatelessWidget {
  const FeedLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: WsColors.bg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 36.r,
              height: 36.r,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  const Color(0xFF5334FE),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'Loading WorkShots…',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: WsColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
