import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/providers/onboarding_provider.dart';

enum CoachMarkArrowPosition { top, bottom, left, right, none }

/// A playful Neo-Brutalist Memphis speech bubble / contextual coach mark hint.
/// Automatically checks visibility against `hintKey` and updates persistence on dismissal.
class NeoCoachMark extends ConsumerStatefulWidget {
  final String hintKey;
  final String title;
  final String message;
  final String badgeText;
  final IconData badgeIcon;
  final Color accentColor;
  final CoachMarkArrowPosition arrowPosition;
  final double arrowOffset;
  final VoidCallback? onDismiss;
  final Widget? child; // Optional wrapped target widget

  const NeoCoachMark({
    super.key,
    required this.hintKey,
    required this.title,
    required this.message,
    this.badgeText = 'DISCOVER ✦',
    this.badgeIcon = Icons.auto_awesome_rounded,
    this.accentColor = AppColors.coralOrange,
    this.arrowPosition = CoachMarkArrowPosition.top,
    this.arrowOffset = 32.0,
    this.onDismiss,
    this.child,
  });

  @override
  ConsumerState<NeoCoachMark> createState() => _NeoCoachMarkState();
}

class _NeoCoachMarkState extends ConsumerState<NeoCoachMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: -2.0, end: 3.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _dismiss() {
    HapticFeedback.lightImpact();
    AppErrors.background(
      ref.read(contextualHintProvider.notifier).dismissHint(widget.hintKey),
      'save dismissed hint',
    );
    widget.onDismiss?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hintStatuses = ref.watch(contextualHintProvider);
    final isDismissed = hintStatuses[widget.hintKey] ?? false;

    // If already dismissed, render only the child if present, or an empty box
    if (isDismissed) {
      return widget.child ?? const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    final bubble = AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, childWidget) {
        return Transform.translate(
          offset: Offset(0, _bounceAnimation.value),
          child: childWidget,
        );
      },
      child: Semantics(
        label: '${widget.badgeText}: ${widget.title}. ${widget.message}',
        hint: 'Double tap to dismiss hint',
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.arrowPosition == CoachMarkArrowPosition.top)
                _buildArrow(
                  isTop: true,
                  outlineColor: outlineColor,
                  cardBg: cardBg,
                ),

              // Main Bubble Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: outlineColor, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: outlineColor,
                      offset: const Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Bar: Badge + Close button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: widget.accentColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: widget.accentColor,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.badgeIcon,
                                size: 12,
                                color: widget.accentColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.badgeText,
                                style: GoogleFonts.fredoka(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      isDark &&
                                          widget.accentColor ==
                                              AppColors.tealMint
                                      ? AppColors.tealMint
                                      : (isDark
                                            ? widget.accentColor
                                            : AppColors.darkOutline),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _dismiss,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: mutedColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Title
                    Text(
                      widget.title,
                      style: GoogleFonts.fredoka(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 3),

                    // Message Body
                    Text(
                      widget.message,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: mutedColor,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Action / Dismiss CTA Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: _dismiss,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: widget.accentColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: outlineColor, width: 1.5),
                          ),
                          child: Text(
                            'Got it ✦',
                            style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color:
                                  widget.accentColor == AppColors.brightYellow
                                  ? AppColors.darkOutline
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (widget.arrowPosition == CoachMarkArrowPosition.bottom)
                _buildArrow(
                  isTop: false,
                  outlineColor: outlineColor,
                  cardBg: cardBg,
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.child != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.arrowPosition == CoachMarkArrowPosition.bottom) bubble,
          widget.child!,
          if (widget.arrowPosition == CoachMarkArrowPosition.top) bubble,
        ],
      );
    }

    return bubble;
  }

  Widget _buildArrow({
    required bool isTop,
    required Color outlineColor,
    required Color cardBg,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: widget.arrowOffset),
      child: CustomPaint(
        size: const Size(16, 8),
        painter: _BubbleArrowPainter(
          isPointingUp: isTop,
          fillColor: cardBg,
          borderColor: outlineColor,
        ),
      ),
    );
  }
}

class _BubbleArrowPainter extends CustomPainter {
  final bool isPointingUp;
  final Color fillColor;
  final Color borderColor;

  _BubbleArrowPainter({
    required this.isPointingUp,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    if (isPointingUp) {
      path.moveTo(0, size.height);
      path.lineTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.close();
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
      path.close();
    }

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _BubbleArrowPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.isPointingUp != isPointingUp;
  }
}
