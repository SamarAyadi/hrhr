import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../workshots/models/workshot_model.dart';
import '../cubit/saved_cubit.dart';
import '../cubit/saved_state.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D1117),
        body: SafeArea(
          child: BlocBuilder<SavedCubit, SavedState>(
            builder: (context, state) {
              if (state is! SavedLoaded) return const SizedBox.shrink();
              return Column(
                children: [
                  _SavedHeader(isGrid: state.isGrid),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                      child: state.isGrid
                          ? _GridView(
                              key: const ValueKey('grid'),
                              items: state.items,
                            )
                          : _ListView(
                              key: const ValueKey('list'),
                              items: state.items,
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _SavedHeader extends StatelessWidget {
  const _SavedHeader({required this.isGrid});
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: const BoxDecoration(
                color: Color(0xFF141B29),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                color: Colors.white,
                size: 24.r,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              'Saved',
              style: GoogleFonts.poppins(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          // Toggle button — shows the alternate layout icon
          GestureDetector(
            onTap: () => context.read<SavedCubit>().toggleLayout(),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: const BoxDecoration(
                color: Color(0xFF141B29),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isGrid
                    ? Icons.view_list_rounded      // showing grid → tap for list
                    : Icons.grid_view_rounded,     // showing list → tap for grid
                color: Colors.white,
                size: 20.r,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Grid layout ───────────────────────────────────────────────────────────────

class _GridView extends StatelessWidget {
  const _GridView({super.key, required this.items});
  final List<WorkshotModel> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 16.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10.h,
        crossAxisSpacing: 6.w,
        childAspectRatio: 0.52,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => _GridCard(item: items[i]),
    );
  }
}

class _GridCard extends StatelessWidget {
  const _GridCard({required this.item});
  final WorkshotModel item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thumbnail
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  item.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFF1C2434),
                  ),
                ),
                // Duration badge
                Positioned(
                  top: 6.h,
                  right: 6.w,
                  child: _DarkPill(text: '1:40'),
                ),
                // Stats row
                Positioned(
                  bottom: 6.h,
                  left: 4.w,
                  right: 4.w,
                  child: Row(
                    children: [
                      _StatBadge(
                        icon: Icons.remove_red_eye_outlined,
                        value: _fmt(item.likes),
                      ),
                      SizedBox(width: 4.w),
                      _StatBadge(
                        icon: Icons.favorite_outline_rounded,
                        value: _fmt(item.comments),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 5.h),

        // Creator info
        Row(
          children: [
            _MiniAvatar(avatarUrl: item.avatarUrl, name: item.fullName),
            SizedBox(width: 5.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.fullName,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    item.headline,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 9.sp,
                      color: const Color(0xFF8895A8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return '$n';
  }
}

// ── List layout ───────────────────────────────────────────────────────────────

class _ListView extends StatelessWidget {
  const _ListView({super.key, required this.items});
  final List<WorkshotModel> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(height: 14.h),
      itemBuilder: (context, i) => _ListCard(item: items[i]),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.item});
  final WorkshotModel item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thumbnail
        SizedBox(
          width: 126.w,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: AspectRatio(
              aspectRatio: 0.72,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    item.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: const Color(0xFF1C2434)),
                  ),
                  // Duration
                  Positioned(
                    top: 6.h,
                    right: 6.w,
                    child: _DarkPill(text: '1:40'),
                  ),
                  // Stats
                  Positioned(
                    bottom: 6.h,
                    left: 4.w,
                    right: 4.w,
                    child: Row(
                      children: [
                        _StatBadge(
                          icon: Icons.remove_red_eye_outlined,
                          value: _fmt(item.likes),
                        ),
                        SizedBox(width: 4.w),
                        _StatBadge(
                          icon: Icons.favorite_outline_rounded,
                          value: _fmt(item.comments),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),

        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name + avatar
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.fullName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  _MiniAvatar(
                    avatarUrl: item.avatarUrl,
                    name: item.fullName,
                    radius: 16.r,
                  ),
                ],
              ),
              SizedBox(height: 3.h),

              // Role + experience
              Row(
                children: [
                  Flexible(
                    child: Text(
                      item.headline,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.sp,
                        color: const Color(0xFF8895A8),
                      ),
                    ),
                  ),
                  if (item.experienceYears != null) ...[
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        '+${item.experienceYears} Yrs',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          color: const Color(0xFF8895A8),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 5.h),

              // Location
              if (item.location != null)
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12.r,
                      color: const Color(0xFF8895A8),
                    ),
                    SizedBox(width: 3.w),
                    Flexible(
                      child: Text(
                        item.location!,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.sp,
                          color: const Color(0xFF8895A8),
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: 6.h),

              // Availability badge
              if (item.isOpenToWork) ...[
                _AvailableBadge(),
                SizedBox(height: 6.h),
              ],

              // Description
              Text(
                item.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  color: const Color(0xFF8895A8),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return '$n';
  }
}

// ── Shared small widgets ──────────────────────────────────────────────────────

class _DarkPill extends StatelessWidget {
  const _DarkPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 9.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.icon, required this.value});
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9.r, color: Colors.white),
          SizedBox(width: 3.w),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 9.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({
    required this.avatarUrl,
    required this.name,
    this.radius,
  });

  final String? avatarUrl;
  final String name;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? 12.r;
    return CircleAvatar(
      radius: r,
      backgroundColor: AppColors.gradientMid,
      backgroundImage:
          avatarUrl != null ? NetworkImage(avatarUrl!) : null,
      child: avatarUrl == null
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                fontSize: r * 0.75,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );
  }
}

class _AvailableBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2E1A),
        border: Border.all(color: const Color(0xFF2CC56F).withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.r,
            height: 5.r,
            decoration: const BoxDecoration(
              color: Color(0xFF2CC56F),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            'Available to hire',
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2CC56F),
            ),
          ),
        ],
      ),
    );
  }
}
