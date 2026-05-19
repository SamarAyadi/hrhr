import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';

/// Circular avatar with an optional online-status dot.
///
/// Used in the chat list tile, conversation header, and new-chat contact list.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.url,
    required this.name,
    required this.isOnline,
    required this.size,
  });

  final String? url;
  final String name;
  final bool isOnline;

  /// Diameter of the avatar circle in logical pixels (use `.r` from ScreenUtil
  /// before passing, e.g. `size: 52.r`).
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: size / 2,
          backgroundImage: url != null ? NetworkImage(url!) : null,
          backgroundColor: AppColors.gradientMid.withValues(alpha: 0.2),
          child: url == null
              ? Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: AppColors.gradientMid,
                    fontWeight: FontWeight.w700,
                    fontSize: size * 0.38,
                  ),
                )
              : null,
        ),
        if (isOnline)
          Positioned(
            right: 1,
            bottom: 1,
            child: Container(
              width: size * 0.27,
              height: size * 0.27,
              decoration: BoxDecoration(
                color: WsColors.openToWork,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
