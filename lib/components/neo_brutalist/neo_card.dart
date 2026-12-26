import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';

enum NeoCardTheme {
  surface, // Warm cream surface
  navy, // Deep navy block
  coral, // Coral orange block
  yellow, // Bright yellow block
  mint, // Teal mint block
  pink, // Rose pink block
  blue, // Soft arcade blue block
}

/// Tactile Card surface container with dark border outline and hard offset shadow.
class NeoCard extends StatefulWidget {
  final Widget child;
  final NeoCardTheme cardTheme;
  final Color? customBackgroundColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double shadowOffset;
  final double borderRadius;
  final Widget? headerTag;

  const NeoCard({
    super.key,
    required this.child,
    this.cardTheme = NeoCardTheme.surface,
    this.customBackgroundColor,
    this.onTap,
    this.padding = const EdgeInsets.all(20.0),
    this.shadowOffset = 4.0,
    this.borderRadius = AppShadows.radiusLg,
    this.headerTag,
  });

  @override
  State<NeoCard> createState() => _NeoCardState();
}

class _NeoCardState extends State<NeoCard> {
  bool _isPressed = false;

  Color get _backgroundColor {
    if (widget.customBackgroundColor != null) {
      return widget.customBackgroundColor!;
    }
    switch (widget.cardTheme) {
      case NeoCardTheme.surface:
        return AppColors.creamSurface;
      case NeoCardTheme.navy:
        return AppColors.deepNavy;
      case NeoCardTheme.coral:
        return AppColors.coralOrange;
      case NeoCardTheme.yellow:
        return AppColors.brightYellow;
      case NeoCardTheme.mint:
        return AppColors.tealMint;
      case NeoCardTheme.pink:
        return AppColors.pinkRose;
      case NeoCardTheme.blue:
        return AppColors.softBlue;
    }
  }

  Color get _borderColor {
    if (widget.cardTheme == NeoCardTheme.navy) {
      return AppColors.warmCream;
    }
    return AppColors.darkOutline;
  }

  @override
  Widget build(BuildContext context) {
    final currentShadow = _isPressed ? 1.0 : widget.shadowOffset;
    final translateOffset = _isPressed ? (widget.shadowOffset - 1.0) : 0.0;

    Widget cardBody = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(translateOffset, translateOffset, 0),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: _borderColor, width: 2.0),
        boxShadow: widget.shadowOffset > 0
            ? [
                BoxShadow(
                  color: _borderColor,
                  offset: Offset(currentShadow, currentShadow),
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius - 2),
        child: Stack(
          children: [
            Padding(padding: widget.padding, child: widget.child),
            if (widget.headerTag != null)
              Positioned(top: 12, right: 12, child: widget.headerTag!),
          ],
        ),
      ),
    );

    if (widget.onTap != null) {
      return GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: cardBody,
      );
    }

    return cardBody;
  }
}
