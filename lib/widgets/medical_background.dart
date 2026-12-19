import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// خلفية طبية هادئة بأشكال مجردة وموجات ناعمة لا تؤثر على وضوح النصوص.
class MedicalBackground extends StatelessWidget {
  const MedicalBackground({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _MedicalWavePainter(),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _MedicalWavePainter extends CustomPainter {
  const _MedicalWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // موجة ناعمة في الزاوية العلوية اليسرى
    final topPaint = Paint()
      ..color = AppTheme.turquoiseColor.withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;

    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.45, 0)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.14,
        0,
        size.height * 0.18,
      )
      ..close();
    canvas.drawPath(topPath, topPaint);

    // دائرة مجردة ناعمة أسفل اليمين
    final circlePaint = Paint()
      ..color = AppTheme.medicalBlueColor.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.88),
      size.shortestSide * 0.28,
      circlePaint,
    );

    // دائرة أصغر باللون الفيروزي
    final accentPaint = Paint()
      ..color = AppTheme.warmYellowColor.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.72),
      size.shortestSide * 0.12,
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
