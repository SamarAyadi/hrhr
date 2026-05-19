import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../routes/app_router.dart';

/// OTP Verification screen — pixel-perfect Figma implementation.
///
/// States:
///  1. Input  — 5-cell OTP, countdown timer, "Verify & Continue" button
///  2. Success — animated card: gradient badge + "Account Created!" + "Let's Start!"
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.contact});

  /// The email or phone number the OTP was sent to.
  final String contact;

  @override
  State<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  static const int _cellCount = 5;
  static const int _resendSeconds = 57;

  final List<TextEditingController> _cells =
      List.generate(_cellCount, (_) => TextEditingController());
  final List<FocusNode> _nodes =
      List.generate(_cellCount, (_) => FocusNode());

  // ── Countdown timer ──────────────────────────────────────────────────────
  late int _secondsLeft;
  Timer? _timer;

  // ── Success state ────────────────────────────────────────────────────────
  bool _showSuccess = false;

  // ── Success animation controller ─────────────────────────────────────────
  late AnimationController _successCtrl;
  late Animation<double> _successScale;
  late Animation<double> _successFade;

  @override
  void initState() {
    super.initState();
    _secondsLeft = _resendSeconds;
    _startTimer();

    // Rebuild so button state reacts to input
    for (final c in _cells) c.addListener(() => setState(() {}));
    // Rebuild border colours on focus change
    for (final n in _nodes) n.addListener(() => setState(() {}));

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _successScale = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
    _successFade = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.easeIn,
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  void _onResend() {
    if (_secondsLeft > 0) return;
    setState(() => _secondsLeft = _resendSeconds);
    _startTimer();
    // TODO(Phase 2): dispatch ResendOtpRequested event
  }

  String get _code => _cells.map((c) => c.text).join();
  bool get _isComplete => _code.length == _cellCount;

  void _onCellChanged(int index, String value) {
    if (value.length == 1 && index < _cellCount - 1) {
      _nodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _onVerify() async {
    if (!_isComplete) return;
    FocusScope.of(context).unfocus();
    // TODO(Phase 2): dispatch OtpVerifyRequested(_code)
    // Simulate success for UI demo
    setState(() => _showSuccess = true);
    await _successCtrl.forward();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _cells) c.dispose();
    for (final n in _nodes) n.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  String _maskedContact(String contact) {
    if (contact.contains('@')) {
      final parts = contact.split('@');
      final name = parts[0];
      final domain = parts[1];
      if (name.length <= 2) return '$name****@$domain';
      return '${name.substring(0, 2)}****@$domain';
    }
    if (contact.length <= 4) return contact;
    final head = contact.substring(0, 4);
    final tail = contact[contact.length - 1];
    return '$head${'*' * (contact.length - 5)}$tail';
  }

  String get _timerLabel {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Page heading + subtitle (outside the card) ────────────
                Text('Verification Code', style: AppTypography.displayMd),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Enter the OTP code sent to ${_maskedContact(widget.contact)}',
                  style: AppTypography.bodyLg
                      .copyWith(color: AppColors.hintText),
                ),
                SizedBox(height: AppSpacing.xl),

                // ── Card — switches between input and success ─────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: child,
                  ),
                  child: _showSuccess
                      ? _SuccessCard(
                          key: const ValueKey('success'),
                          scaleAnim: _successScale,
                          fadeAnim: _successFade,
                          onStart: () => context.go(AppRoutes.login),
                        )
                      : _OtpCard(
                          key: const ValueKey('otp'),
                          cells: _cells,
                          nodes: _nodes,
                          isComplete: _isComplete,
                          secondsLeft: _secondsLeft,
                          timerLabel: _timerLabel,
                          onCellChanged: _onCellChanged,
                          onVerify: _onVerify,
                          onResend: _onResend,
                        ),
                ),

                SizedBox(height: AppSpacing.xxl),

                // ── "Need help?" footer ───────────────────────────────────
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Need help?  ',
                          style: AppTypography.bodyMd
                              .copyWith(color: AppColors.hintText)),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'Contact Support',
                          style: AppTypography.labelLg
                              .copyWith(color: AppColors.linkBlue),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// OTP Input Card
// ─────────────────────────────────────────────────────────────────────────────

class _OtpCard extends StatelessWidget {
  const _OtpCard({
    super.key,
    required this.cells,
    required this.nodes,
    required this.isComplete,
    required this.secondsLeft,
    required this.timerLabel,
    required this.onCellChanged,
    required this.onVerify,
    required this.onResend,
  });

  final List<TextEditingController> cells;
  final List<FocusNode> nodes;
  final bool isComplete;
  final int secondsLeft;
  final String timerLabel;
  final void Function(int, String) onCellChanged;
  final VoidCallback onVerify;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Verification Code',
              style: AppTypography.labelMd
                  .copyWith(color: AppColors.hintText)),
          SizedBox(height: AppSpacing.md),

          // ── OTP cells ───────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              cells.length,
              (i) => _OtpCell(
                controller: cells[i],
                focusNode: nodes[i],
                onChanged: (v) => onCellChanged(i, v),
              ),
            ),
          ),

          SizedBox(height: AppSpacing.lg),

          // ── Resend row ───────────────────────────────────────────────
          Center(
            child: Column(
              children: [
                Text(
                  "Didn't receive the code?",
                  style: AppTypography.bodyMd
                      .copyWith(color: AppColors.hintText),
                ),
                SizedBox(height: 4.h),
                GestureDetector(
                  onTap: secondsLeft == 0 ? onResend : null,
                  child: Text(
                    secondsLeft > 0
                        ? 'Resend in $timerLabel'
                        : 'Resend',
                    style: AppTypography.labelLg
                        .copyWith(color: AppColors.linkBlue),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.xl),
          GradientButton(
            label: 'Verify & Continue',
            onPressed: isComplete ? onVerify : null,
            enabled: isComplete,
          ),
          SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

// ── Single OTP cell ───────────────────────────────────────────────────────────

class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isFilled = controller.text.isNotEmpty;
    final isFocused = focusNode.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 52.w,
      height: 52.h,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isFocused
              ? AppColors.gradientMid
              : isFilled
                  ? AppColors.gradientStart.withValues(alpha: 0.5)
                  : AppColors.border,
          width: isFocused ? 1.8 : 1.2,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColors.gradientMid.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        style: AppTypography.h3.copyWith(color: AppColors.heading),
        keyboardType: TextInputType.number,
        inputFormatters: [
          LengthLimitingTextInputFormatter(1),
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: const InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          counterText: '',
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Success Card
// ─────────────────────────────────────────────────────────────────────────────

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({
    super.key,
    required this.scaleAnim,
    required this.fadeAnim,
    required this.onStart,
  });

  final Animation<double> scaleAnim;
  final Animation<double> fadeAnim;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          SizedBox(height: AppSpacing.lg),

          // ── Gradient badge ────────────────────────────────────────────
          ScaleTransition(
            scale: scaleAnim,
            child: FadeTransition(
              opacity: fadeAnim,
              child: _GradientBadge(),
            ),
          ),

          SizedBox(height: AppSpacing.lg),
          Text('Account Created!', style: AppTypography.h2),
          SizedBox(height: AppSpacing.sm),
          Text(
            'You have successfully created\nyour account.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd
                .copyWith(color: AppColors.hintText),
          ),

          SizedBox(height: AppSpacing.xl),
          GradientButton(label: "Let's Start!", onPressed: onStart),
          SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _GradientBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88.r,
      height: 88.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft glow ring
          Container(
            width: 88.r,
            height: 88.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.gradientStart.withValues(alpha: 0.20),
                  AppColors.gradientMid.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Inner gradient circle
          Container(
            width: 64.r,
            height: 64.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF9D5FF),
                  Color(0xFFE5DFFF),
                ],
              ),
            ),
            child: Center(
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) =>
                    AppColors.primaryGradient.createShader(bounds),
                child: Icon(
                  Icons.check_rounded,
                  size: 30.r,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared card shell
// ─────────────────────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
