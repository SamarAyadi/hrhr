import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';

class GradientOrb extends StatelessWidget {
  const GradientOrb({
    super.key,
    required this.icon,
    this.size,
    this.iconSize,
  });

  final IconData icon;
  final double? size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final orbSize = size ?? 90.r;
    return Container(
      width: orbSize,
      height: orbSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradientVertical,
        boxShadow: [
          BoxShadow(
            color: AppColors.gradientMid.withValues(alpha: 0.45),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.gradientStart.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: iconSize ?? orbSize * 0.44,
      ),
    );
  }
}
