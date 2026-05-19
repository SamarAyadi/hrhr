import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';

/// Animated segmented toggle for Email / Phone Number.
///
/// Background: soft pastel gradient ([AppColors.softToggleGradient]).
/// Selected tab: sliding white pill with a subtle shadow.
/// Both tab labels use dark navy text — selected is bold, unselected is regular.
class AuthToggle extends StatefulWidget {
  const AuthToggle({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    this.labels = const ['Email', 'Phone Number'],
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  State<AuthToggle> createState() => _AuthToggleState();
}

class _AuthToggleState extends State<AuthToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slide = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    if (widget.selectedIndex == 1) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(AuthToggle old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) {
      widget.selectedIndex == 0 ? _controller.reverse() : _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final count = widget.labels.length;
        final pillWidth = totalWidth / count;
        const margin = 3.0;

        return Container(
          height: 48.h,
          decoration: BoxDecoration(
            gradient: AppColors.softToggleGradient,
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          ),
          child: Stack(
            children: [
              // ── Sliding white pill ───────────────────────────────────────
              AnimatedBuilder(
                animation: _slide,
                builder: (_, child) => Positioned(
                  left: _slide.value * (totalWidth - pillWidth) + margin,
                  top: margin,
                  bottom: margin,
                  width: pillWidth - margin * 2,
                  child: child!,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusFull),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Tab labels ────────────────────────────────────────────────
              Row(
                children: List.generate(count, (i) {
                  final isSelected = i == widget.selectedIndex;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onChanged(i),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.heading,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                          child: Text(widget.labels[i]),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
