import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/constants/app_colors.dart';

/// Renders a company logo inside a white rounded square with shadow.
/// Supports: meta, microsoft, google, amazon — falls back to initials.
class CompanyLogoWidget extends StatelessWidget {
  const CompanyLogoWidget({
    super.key,
    required this.companyId,
    required this.companyName,
    this.size = 54,
    this.borderRadius,
  });

  final String companyId;
  final String companyName;
  final double size;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final r = borderRadius ?? (size * 0.22);
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(child: _logo()),
    );
  }

  Widget _logo() {
    switch (companyId) {
      case 'meta':
        return Icon(
          Icons.facebook_rounded,
          size: (size * 0.55).r,
          color: const Color(0xFF1877F2),
        );
      case 'microsoft':
        return SizedBox(
          width: (size * 0.52).r,
          height: (size * 0.52).r,
          child: CustomPaint(painter: _MicrosoftLogoPainter()),
        );
      case 'google':
        return SizedBox(
          width: (size * 0.52).r,
          height: (size * 0.52).r,
          child: CustomPaint(painter: _GoogleLogoPainter()),
        );
      case 'amazon':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_rounded,
              size: (size * 0.48).r,
              color: const Color(0xFF232F3E),
            ),
          ],
        );
      case 'apple':
        return Icon(
          Icons.apple_rounded,
          size: (size * 0.52).r,
          color: const Color(0xFF1D1D1F),
        );
      default:
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
          child: Text(
            companyName.isNotEmpty ? companyName[0].toUpperCase() : '?',
            style: GoogleFonts.poppins(
              fontSize: (size * 0.42).sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        );
    }
  }
}

// ── Microsoft 4-square logo painter ──────────────────────────────────────────

class _MicrosoftLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final half = size.width / 2;
    final gap = size.width * 0.09;
    final sq = half - gap / 2;
    final p = Paint()..style = PaintingStyle.fill;

    p.color = const Color(0xFFF25022);
    canvas.drawRect(Rect.fromLTWH(0, 0, sq, sq), p);

    p.color = const Color(0xFF7FBA00);
    canvas.drawRect(Rect.fromLTWH(half + gap / 2, 0, sq, sq), p);

    p.color = const Color(0xFF00A4EF);
    canvas.drawRect(Rect.fromLTWH(0, half + gap / 2, sq, sq), p);

    p.color = const Color(0xFFFFB900);
    canvas.drawRect(
        Rect.fromLTWH(half + gap / 2, half + gap / 2, sq, sq), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ── Google 'G' logo painter ───────────────────────────────────────────────────

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    final colors = [
      const Color(0xFF4285F4), // blue (top)
      const Color(0xFFEA4335), // red (top-left)
      const Color(0xFFFBBC05), // yellow (bottom-left)
      const Color(0xFF34A853), // green (bottom)
    ];

    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.butt;

    // Draw 4 arcs
    final sweeps = [
      [0.0, 1.2],          // blue
      [1.2, 1.2],          // red
      [2.4, 0.8],          // yellow
      [3.2, 1.1],          // green
    ];
    for (int i = 0; i < 4; i++) {
      p.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r - p.strokeWidth / 2),
        sweeps[i][0],
        sweeps[i][1],
        false,
        p,
      );
    }

    // Horizontal bar of G
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(size.width, cy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
