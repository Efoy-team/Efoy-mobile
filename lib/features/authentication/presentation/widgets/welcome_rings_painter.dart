import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Paints the decorative concentric rings and solid center circle on the Welcome screen.
class WelcomeRingsPainter extends CustomPainter {
  const WelcomeRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.77, size.height * 0.35);

    final ringPaint = Paint()
      ..color = AppColors.onDarkMuted.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final outerRadius = size.width * 0.54;
    final innerRadius = size.width * 0.31;
    final coreRadius = size.width * 0.155;

    canvas.drawCircle(center, outerRadius, ringPaint);
    canvas.drawCircle(center, innerRadius, ringPaint);

    final corePaint = Paint()
      ..color = AppColors.brandBrown
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, coreRadius, corePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
