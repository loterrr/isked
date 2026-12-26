import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum NeoAvatarSize { small, medium, large }

/// Tactile Neo-Brutalist Avatar with vibrant background fill & status indicator.
class NeoAvatar extends StatelessWidget {
  final String? emoji;
  final String? initials;
  final String? imageUrl;
  final NeoAvatarSize size;
  final Color backgroundColor;
  final bool showStatus;
  final Color statusColor;

  const NeoAvatar({
    super.key,
    this.emoji,
    this.initials,
    this.imageUrl,
    this.size = NeoAvatarSize.medium,
    this.backgroundColor = AppColors.tealMint,
    this.showStatus = false,
    this.statusColor = AppColors.brightYellow,
  });

  double get _dimension {
    switch (size) {
      case NeoAvatarSize.small:
        return 36.0;
      case NeoAvatarSize.medium:
        return 48.0;
      case NeoAvatarSize.large:
        return 64.0;
    }
  }

  double get _fontSize {
    switch (size) {
      case NeoAvatarSize.small:
        return 16.0;
      case NeoAvatarSize.medium:
        return 22.0;
      case NeoAvatarSize.large:
        return 30.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget avatarContent;

    if (imageUrl != null) {
      avatarContent = Image.network(imageUrl!, fit: BoxFit.cover);
    } else if (emoji != null) {
      avatarContent = Text(emoji!, style: TextStyle(fontSize: _fontSize));
    } else if (initials != null) {
      avatarContent = Text(
        initials!.toUpperCase(),
        style: AppTypography.h3(
          color: AppColors.darkOutline,
        ).copyWith(fontSize: _fontSize * 0.7),
      );
    } else {
      avatarContent = Icon(
        Icons.person,
        size: _fontSize,
        color: AppColors.darkOutline,
      );
    }

    return Stack(
      children: [
        Container(
          width: _dimension,
          height: _dimension,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.darkOutline, width: 2.0),
            boxShadow: const [
              BoxShadow(
                color: AppColors.darkOutline,
                offset: Offset(2.5, 2.5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Center(child: avatarContent),
        ),
        if (showStatus)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: _dimension * 0.32,
              height: _dimension * 0.32,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.darkOutline, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
