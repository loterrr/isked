import 'package:flutter/material.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';

/// A Neo-Brutalist shimmer skeleton loader box for smooth asynchronous data loading states.
class NeoSkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool hasBorder;

  const NeoSkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12.0,
    this.hasBorder = true,
  });

  @override
  State<NeoSkeletonBox> createState() => _NeoSkeletonBoxState();
}

class _NeoSkeletonBoxState extends State<NeoSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 0.35,
      end: 0.85,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? AppColors.deepNavySurface
        : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: baseColor.withValues(alpha: _pulseAnimation.value),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: widget.hasBorder
                ? Border.all(
                    color: outlineColor.withValues(alpha: 0.3),
                    width: 1.5,
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// A full card skeleton placeholder matching Neo-Brutalist cards.
class NeoSkeletonCard extends StatelessWidget {
  final double? height;
  final bool isHero;

  const NeoSkeletonCard({super.key, this.height, this.isHero = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;

    Widget content = isHero
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  NeoSkeletonBox(width: 90, height: 20, borderRadius: 8),
                  NeoSkeletonBox(width: 60, height: 16, borderRadius: 6),
                ],
              ),
              const SizedBox(height: 10),
              const NeoSkeletonBox(
                width: double.infinity,
                height: 20,
                borderRadius: 8,
              ),
              const SizedBox(height: 6),
              const NeoSkeletonBox(width: 150, height: 14, borderRadius: 6),
              const SizedBox(height: 10),
              Row(
                children: const [
                  NeoSkeletonBox(width: 80, height: 18, borderRadius: 6),
                  SizedBox(width: 8),
                  NeoSkeletonBox(width: 100, height: 18, borderRadius: 6),
                ],
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  NeoSkeletonBox(width: 130, height: 16, borderRadius: 6),
                  NeoSkeletonBox(width: 50, height: 14, borderRadius: 6),
                ],
              ),
              const SizedBox(height: 6),
              const NeoSkeletonBox(width: 180, height: 12, borderRadius: 4),
            ],
          );

    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(
          isHero ? 24 : AppSpacing.cardRadius,
        ),
        border: Border.all(color: outlineColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: outlineColor,
            offset: const Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: height != null
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(width: 320, child: content),
            )
          : content,
    );
  }
}
