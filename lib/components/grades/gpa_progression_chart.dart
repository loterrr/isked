import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/domain/engine/gpa_calculator.dart';

enum ChartMetricType { cumulativeGpa, termGpa }

/// Interactive Neo-Brutalist Multi-Term GPA Progression Curve.
class GpaProgressionChart extends StatefulWidget {
  final List<TermGpaPoint> trendPoints;
  final GpaScaleType scaleType;
  final bool isDark;

  const GpaProgressionChart({
    super.key,
    required this.trendPoints,
    required this.scaleType,
    required this.isDark,
  });

  @override
  State<GpaProgressionChart> createState() => _GpaProgressionChartState();
}

class _GpaProgressionChartState extends State<GpaProgressionChart> {
  ChartMetricType _selectedMetric = ChartMetricType.cumulativeGpa;
  int? _selectedPointIndex;

  @override
  void initState() {
    super.initState();
    if (widget.trendPoints.isNotEmpty) {
      _selectedPointIndex = widget.trendPoints.length - 1;
    }
  }

  @override
  void didUpdateWidget(covariant GpaProgressionChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trendPoints.isNotEmpty &&
        (_selectedPointIndex == null ||
            _selectedPointIndex! >= widget.trendPoints.length)) {
      _selectedPointIndex = widget.trendPoints.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = widget.isDark
        ? AppColors.textMutedDark
        : AppColors.textMuted;
    final cardBg = widget.isDark
        ? AppColors.deepNavySurface
        : AppColors.creamSurface;
    final outlineColor = widget.isDark
        ? AppColors.warmCream
        : AppColors.darkOutline;

    if (widget.trendPoints.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedPoint =
        (_selectedPointIndex != null &&
            _selectedPointIndex! < widget.trendPoints.length)
        ? widget.trendPoints[_selectedPointIndex!]
        : widget.trendPoints.last;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: outlineColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: outlineColor,
            offset: const Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brightYellow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.darkOutline,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: const [
                        Icon(
                          Icons.show_chart_rounded,
                          size: 14,
                          color: AppColors.darkOutline,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'MULTI-YEAR TREND ✦',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkOutline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Metric Switcher Toggle
              Container(
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? AppColors.deepNavy
                      : AppColors.warmCream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: outlineColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTogglePill(
                      'Cumulative',
                      ChartMetricType.cumulativeGpa,
                      outlineColor,
                    ),
                    _buildTogglePill(
                      'Term GPA',
                      ChartMetricType.termGpa,
                      outlineColor,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Title & Selected Term Banner
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedMetric == ChartMetricType.cumulativeGpa
                        ? 'Cumulative GPA Progression'
                        : 'Semester-by-Semester GPA',
                    style: GoogleFonts.fredoka(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  Text(
                    '${widget.trendPoints.length} academic terms recorded',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),

              // Current Selected GPA Value
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.coralOrange,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.darkOutline, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.darkOutline,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                child: Text(
                  _selectedMetric == ChartMetricType.cumulativeGpa
                      ? selectedPoint.cumulativeGpa.toStringAsFixed(2)
                      : selectedPoint.termGpa.toStringAsFixed(2),
                  style: GoogleFonts.fredoka(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Chart Canvas
          SizedBox(
            height: 180,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapDown: (details) {
                    _handleTap(details.localPosition, constraints.maxWidth);
                  },
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, 180),
                    painter: _GpaChartPainter(
                      points: widget.trendPoints,
                      metricType: _selectedMetric,
                      scaleType: widget.scaleType,
                      selectedIndex: _selectedPointIndex,
                      isDark: widget.isDark,
                      outlineColor: outlineColor,
                      textColor: textColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Selected Point Details Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.deepNavy : AppColors.warmCream,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: outlineColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedPoint.termName,
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${selectedPoint.subjectCount} Courses • ${selectedPoint.termUnits.toStringAsFixed(1)} Units Term (${selectedPoint.cumulativeUnits.toStringAsFixed(1)} Total Units)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Running CGPA: ${selectedPoint.cumulativeGpa.toStringAsFixed(2)}',
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tealMint,
                      ),
                    ),
                    Text(
                      'Term GPA: ${selectedPoint.termGpa.toStringAsFixed(2)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTogglePill(
    String label,
    ChartMetricType type,
    Color outlineColor,
  ) {
    final isSelected = _selectedMetric == type;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedMetric = type);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.tealMint : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.deepNavy
                : (widget.isDark
                      ? AppColors.textMutedDark
                      : AppColors.textMuted),
          ),
        ),
      ),
    );
  }

  void _handleTap(Offset position, double width) {
    if (widget.trendPoints.isEmpty) return;
    const leftPadding = 36.0;
    const rightPadding = 20.0;
    final chartWidth = width - leftPadding - rightPadding;
    final step = widget.trendPoints.length > 1
        ? chartWidth / (widget.trendPoints.length - 1)
        : 0.0;

    int closestIdx = 0;
    double minDiff = double.infinity;

    for (int i = 0; i < widget.trendPoints.length; i++) {
      final x = widget.trendPoints.length == 1
          ? (leftPadding + chartWidth / 2)
          : (leftPadding + i * step);
      final diff = (position.dx - x).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closestIdx = i;
      }
    }

    if (_selectedPointIndex != closestIdx) {
      HapticFeedback.lightImpact();
      setState(() => _selectedPointIndex = closestIdx);
    }
  }
}

class _GpaChartPainter extends CustomPainter {
  final List<TermGpaPoint> points;
  final ChartMetricType metricType;
  final GpaScaleType scaleType;
  final int? selectedIndex;
  final bool isDark;
  final Color outlineColor;
  final Color textColor;
  final Color mutedColor;

  _GpaChartPainter({
    required this.points,
    required this.metricType,
    required this.scaleType,
    required this.selectedIndex,
    required this.isDark,
    required this.outlineColor,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const topPadding = 16.0;
    const bottomPadding = 30.0;
    const leftPadding = 36.0;
    const rightPadding = 20.0;

    final chartWidth = size.width - leftPadding - rightPadding;
    final chartHeight = size.height - topPadding - bottomPadding;

    // Determine scale min/max
    final double maxVal;
    final double minVal;
    final bool invertScale; // Philippine scale: 1.0 is top, 5.0 is bottom

    switch (scaleType) {
      case GpaScaleType.philippine5Point:
        maxVal = 3.0; // bottom baseline
        minVal = 1.0; // top baseline
        invertScale = true;
        break;
      case GpaScaleType.us4Point:
        maxVal = 4.0; // top
        minVal = 2.0; // bottom
        invertScale = false;
        break;
      case GpaScaleType.percentage:
        maxVal = 100.0;
        minVal = 75.0;
        invertScale = false;
        break;
    }

    double normalizeY(double val) {
      final clamped = val.clamp(min(minVal, maxVal), max(minVal, maxVal));
      if (invertScale) {
        // 1.0 -> topPadding, 3.0 -> topPadding + chartHeight
        final factor = (clamped - minVal) / (maxVal - minVal);
        return topPadding + (factor * chartHeight);
      } else {
        // 4.0 -> topPadding, 2.0 -> topPadding + chartHeight
        final factor = (maxVal - clamped) / (maxVal - minVal);
        return topPadding + (factor * chartHeight);
      }
    }

    // 1. Draw Grid Lines & Honors Thresholds
    final gridPaint = Paint()
      ..color = outlineColor.withValues(alpha: 0.15)
      ..strokeWidth = 1.0;

    final honorsPaint = Paint()
      ..color = AppColors.tealMint.withValues(alpha: 0.35)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Reference lines
    final List<({double val, String label, bool isHonors})> referenceLines;
    if (scaleType == GpaScaleType.philippine5Point) {
      referenceLines = [
        (val: 1.0, label: '1.0', isHonors: false),
        (val: 1.25, label: 'Summa', isHonors: true),
        (val: 1.75, label: 'Cum Laude', isHonors: true),
        (val: 3.0, label: '3.0', isHonors: false),
      ];
    } else if (scaleType == GpaScaleType.us4Point) {
      referenceLines = [
        (val: 4.0, label: '4.0', isHonors: false),
        (val: 3.9, label: 'Summa', isHonors: true),
        (val: 3.5, label: 'Cum Laude', isHonors: true),
        (val: 2.0, label: '2.0', isHonors: false),
      ];
    } else {
      referenceLines = [
        (val: 100.0, label: '100%', isHonors: false),
        (val: 96.0, label: 'Highest', isHonors: true),
        (val: 88.0, label: 'Honors', isHonors: true),
        (val: 75.0, label: '75%', isHonors: false),
      ];
    }

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (final ref in referenceLines) {
      final y = normalizeY(ref.val);
      if (ref.isHonors) {
        _drawDashedLine(
          canvas,
          Offset(leftPadding, y),
          Offset(size.width - rightPadding, y),
          honorsPaint,
        );
      } else {
        canvas.drawLine(
          Offset(leftPadding, y),
          Offset(size.width - rightPadding, y),
          gridPaint,
        );
      }

      textPainter.text = TextSpan(
        text: ref.label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: ref.isHonors ? FontWeight.w700 : FontWeight.w500,
          color: ref.isHonors ? AppColors.tealMint : mutedColor,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(2, y - 6));
    }

    // 2. Compute Offset Points
    final List<Offset> chartPoints = [];
    final stepX = points.length > 1 ? chartWidth / (points.length - 1) : 0.0;

    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? (leftPadding + chartWidth / 2)
          : (leftPadding + i * stepX);
      final val = metricType == ChartMetricType.cumulativeGpa
          ? points[i].cumulativeGpa
          : points[i].termGpa;
      final y = normalizeY(val);
      chartPoints.add(Offset(x, y));
    }

    // 3. Draw Gradient Fill Area
    if (chartPoints.isNotEmpty) {
      final path = Path();
      path.moveTo(chartPoints.first.dx, chartPoints.first.dy);

      for (int i = 1; i < chartPoints.length; i++) {
        final p0 = chartPoints[i - 1];
        final p1 = chartPoints[i];
        final midX = (p0.dx + p1.dx) / 2;
        path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final fillPath = Path.from(path)
        ..lineTo(chartPoints.last.dx, topPadding + chartHeight)
        ..lineTo(chartPoints.first.dx, topPadding + chartHeight)
        ..close();

      final fillGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.coralOrange.withValues(alpha: 0.25),
          AppColors.coralOrange.withValues(alpha: 0.02),
        ],
      );

      final fillPaint = Paint()
        ..shader = fillGradient.createShader(
          Rect.fromLTWH(0, topPadding, size.width, chartHeight),
        );
      canvas.drawPath(fillPath, fillPaint);

      // 4. Draw Thick Curve Line with Shadow
      final shadowLinePaint = Paint()
        ..color = outlineColor
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final strokeLinePaint = Paint()
        ..color = AppColors.coralOrange
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Draw shadow
      canvas.save();
      canvas.translate(2, 2);
      canvas.drawPath(path, shadowLinePaint);
      canvas.restore();

      // Draw main line
      canvas.drawPath(path, strokeLinePaint);
    }

    // 5. Draw Interactive Nodes
    for (int i = 0; i < chartPoints.length; i++) {
      final pt = chartPoints[i];
      final isSelected = selectedIndex == i;

      // Node Shadow
      canvas.drawCircle(
        Offset(pt.dx + 1.5, pt.dy + 1.5),
        isSelected ? 8.0 : 5.0,
        Paint()..color = outlineColor,
      );

      // Node Fill
      final nodePaint = Paint()
        ..color = isSelected ? AppColors.brightYellow : Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, isSelected ? 7.0 : 4.5, nodePaint);

      // Node Border
      final nodeBorderPaint = Paint()
        ..color = outlineColor
        ..strokeWidth = isSelected ? 2.5 : 1.8
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pt, isSelected ? 7.0 : 4.5, nodeBorderPaint);

      // Term Label on X-Axis
      final termText = points[i].termName;
      final shortLabel = termText.length > 8
          ? '${termText.substring(0, 7)}…'
          : termText;

      textPainter.text = TextSpan(
        text: shortLabel,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? (isDark ? AppColors.coralOrange : AppColors.darkOutline)
              : mutedColor,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(pt.dx - (textPainter.width / 2), size.height - 18),
      );
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double currentX = start.dx;

    while (currentX < end.dx) {
      canvas.drawLine(
        Offset(currentX, start.dy),
        Offset(min(currentX + dashWidth, end.dx), start.dy),
        paint,
      );
      currentX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _GpaChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.metricType != metricType ||
        oldDelegate.scaleType != scaleType ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.isDark != isDark;
  }
}
