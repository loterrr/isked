import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Custom canvas painter for Modern Memphis decorative elements.
/// Draws subtle floating concentric arcs, squiggles, dot grids, and organic blobs.
class MemphisBackgroundPainter extends CustomPainter {
  final Color primaryArcColor;
  final Color secondaryDotColor;
  final Color squiggleColor;
  final double opacity;

  MemphisBackgroundPainter({
    this.primaryArcColor = AppColors.brightYellow,
    this.secondaryDotColor = AppColors.coralOrange,
    this.squiggleColor = AppColors.tealMint,
    this.opacity = 0.35,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Concentric Arcs (Top Right)
    final arcPaint = Paint()
      ..color = primaryArcColor.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final center = Offset(size.width * 0.85, size.height * 0.15);
    for (double r = 25; r <= 85; r += 20) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 4,
        math.pi,
        false,
        arcPaint,
      );
    }

    // 2. Polka Dot Grid (Bottom Left)
    final dotPaint = Paint()
      ..color = secondaryDotColor.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    const double gridSpacing = 16.0;
    final startX = size.width * 0.05;
    final startY = size.height * 0.65;
    for (int row = 0; row < 5; row++) {
      for (int col = 0; col < 5; col++) {
        canvas.drawCircle(
          Offset(startX + (col * gridSpacing), startY + (row * gridSpacing)),
          2.5,
          dotPaint,
        );
      }
    }

    // 3. Wavy Squiggle (Center Left)
    final squigglePaint = Paint()
      ..color = squiggleColor.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final Path squigglePath = Path();
    double sx = size.width * 0.08;
    double sy = size.height * 0.35;
    squigglePath.moveTo(sx, sy);
    for (int i = 0; i < 4; i++) {
      squigglePath.relativeCubicTo(10, -12, 20, 12, 30, 0);
    }
    canvas.drawPath(squigglePath, squigglePaint);

    // 4. Floating Cross Marks (+)
    final crossPaint = Paint()
      ..color = AppColors.pinkRose.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final crossOffset = Offset(size.width * 0.75, size.height * 0.75);
    canvas.drawLine(
      crossOffset - const Offset(8, 0),
      crossOffset + const Offset(8, 0),
      crossPaint,
    );
    canvas.drawLine(
      crossOffset - const Offset(0, 8),
      crossOffset + const Offset(0, 8),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant MemphisBackgroundPainter oldDelegate) => false;
}

/// Memphis Background Wrapper Widget.
class MemphisBackgroundWrapper extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const MemphisBackgroundWrapper({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor ?? AppColors.deepNavy,
      child: CustomPaint(
        painter: MemphisBackgroundPainter(
          opacity: backgroundColor == AppColors.deepNavy ? 0.3 : 0.25,
        ),
        child: child,
      ),
    );
  }
}
