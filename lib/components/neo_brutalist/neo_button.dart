import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';

enum NeoButtonVariant {
  primary, // Coral Orange
  secondary, // Bright Yellow
  mint, // Teal Mint
  pink, // Rose Pink
  navy, // Deep Navy anchor
  surface, // Warm Cream / White
  ghost, // Transparent with dark border
}

enum NeoButtonSize { small, medium, large }

/// Tactile Neo-Brutalist Button with spring shadow-compression physics.
class NeoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final NeoButtonVariant variant;
  final NeoButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isFullWidth;
  final bool isPill;
  final bool isLoading;

  const NeoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = NeoButtonVariant.primary,
    this.size = NeoButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.isFullWidth = false,
    this.isPill = false,
    this.isLoading = false,
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  Color get _backgroundColor {
    if (widget.onPressed == null) return Colors.grey.shade300;
    switch (widget.variant) {
      case NeoButtonVariant.primary:
        return AppColors.coralOrange;
      case NeoButtonVariant.secondary:
        return AppColors.brightYellow;
      case NeoButtonVariant.mint:
        return AppColors.tealMint;
      case NeoButtonVariant.pink:
        return AppColors.pinkRose;
      case NeoButtonVariant.navy:
        return AppColors.deepNavy;
      case NeoButtonVariant.surface:
        return AppColors.creamSurface;
      case NeoButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color get _textColor {
    if (widget.onPressed == null) return Colors.grey.shade600;
    switch (widget.variant) {
      case NeoButtonVariant.primary:
      case NeoButtonVariant.navy:
      case NeoButtonVariant.pink:
        return Colors.white;
      case NeoButtonVariant.secondary:
      case NeoButtonVariant.mint:
      case NeoButtonVariant.surface:
      case NeoButtonVariant.ghost:
        return AppColors.darkOutline;
    }
  }

  double get _height {
    switch (widget.size) {
      case NeoButtonSize.small:
        return 44.0;
      case NeoButtonSize.medium:
        return 48.0;
      case NeoButtonSize.large:
        return 56.0;
    }
  }

  EdgeInsets get _padding {
    switch (widget.size) {
      case NeoButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
      case NeoButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
      case NeoButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 28, vertical: 16);
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case NeoButtonSize.small:
        return 13.0;
      case NeoButtonSize.medium:
        return 15.0;
      case NeoButtonSize.large:
        return 17.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shadowOffset = _isPressed ? 1.0 : 4.0;
    final translateOffset = _isPressed ? 3.0 : 0.0;
    final borderRadius = widget.isPill
        ? AppShadows.borderPill
        : BorderRadius.circular(widget.size == NeoButtonSize.small ? 14 : 20);

    Widget content = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(_textColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: _fontSize + 3, color: _textColor),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: AppTypography.buttonLabel(
            color: _textColor,
          ).copyWith(fontSize: _fontSize),
        ),
        if (widget.trailingIcon != null && !widget.isLoading) ...[
          const SizedBox(width: 8),
          Icon(widget.trailingIcon, size: _fontSize + 3, color: _textColor),
        ],
      ],
    );

    return GestureDetector(
      onTapDown: (widget.onPressed == null || widget.isLoading)
          ? null
          : (_) {
              setState(() => _isPressed = true);
            },
      onTapUp: (widget.onPressed == null || widget.isLoading)
          ? null
          : (_) {
              setState(() => _isPressed = false);
              widget.onPressed?.call();
            },
      onTapCancel: (widget.onPressed == null || widget.isLoading)
          ? null
          : () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutCubic,
        height: _height,
        transform: Matrix4.translationValues(
          translateOffset,
          translateOffset,
          0,
        ),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: borderRadius,
          border: Border.all(color: AppColors.darkOutline, width: 2.0),
          boxShadow: widget.onPressed == null
              ? null
              : [
                  BoxShadow(
                    color: AppColors.darkOutline,
                    offset: Offset(shadowOffset, shadowOffset),
                    blurRadius: 0,
                  ),
                ],
        ),
        padding: _padding,
        child: content,
      ),
    );
  }
}
