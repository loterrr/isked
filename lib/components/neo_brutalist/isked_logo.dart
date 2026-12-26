import 'package:flutter/material.dart';
import 'package:isked/core/theme/app_colors.dart';

/// Neo-Brutalist Memphis Calendar Logo.
///
/// Features top binder rings, a vibrant coral header, warm cream calendar page,
/// bold outlines with hard offset shadow, and a 6-block colorful schedule grid.
class IskedCalendarLogo extends StatelessWidget {
  final double size;
  final bool hasGlow;
  final double glowIntensity;

  const IskedCalendarLogo({
    super.key,
    this.size = 88,
    this.hasGlow = false,
    this.glowIntensity = 0.2,
  });

  @override
  Widget build(BuildContext context) {
    final scale = size / 88.0;
    final outlineColor = AppColors.darkOutline;

    return Container(
      width: size,
      height: size,
      color: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Calendar Main Body (Warm Cream Page with crisp outline)
          Positioned(
            left: 0,
            top: 9 * scale,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.warmCream,
                borderRadius: BorderRadius.circular(16 * scale),
                border: Border.all(color: outlineColor, width: 3.0 * scale),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13 * scale),
                child: Column(
                  children: [
                    // Top Calendar Header Banner (Coral)
                    Container(
                      height: 24 * scale,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.coralOrange,
                        border: Border(
                          bottom: BorderSide(
                            color: outlineColor,
                            width: 2.5 * scale,
                          ),
                        ),
                      ),
                    ),

                    // Calendar Grid Area (6 Colorful Schedule Blocks)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(7 * scale),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Row 1
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildBlock(AppColors.coralOrange, scale),
                                _buildBlock(AppColors.tealMint, scale),
                                _buildBlock(AppColors.brightYellow, scale),
                              ],
                            ),
                            // Row 2
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildBlock(AppColors.softBlue, scale),
                                _buildBlock(AppColors.pinkRose, scale),
                                _buildBlock(AppColors.lavenderPurple, scale),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Top Binder Spiral Loops (Yellow Pins with dark outlines)
          // Left Ring
          Positioned(
            left: 18 * scale,
            top: 0,
            child: _buildBinderRing(scale, outlineColor),
          ),
          // Right Ring
          Positioned(
            right: 18 * scale,
            top: 0,
            child: _buildBinderRing(scale, outlineColor),
          ),
        ],
      ),
    );
  }

  Widget _buildBinderRing(double scale, Color outlineColor) {
    return Container(
      width: 14 * scale,
      height: 20 * scale,
      decoration: BoxDecoration(
        color: AppColors.brightYellow,
        borderRadius: BorderRadius.circular(7 * scale),
        border: Border.all(color: outlineColor, width: 2.5 * scale),
        boxShadow: [
          BoxShadow(
            color: outlineColor.withValues(alpha: 0.3),
            offset: Offset(1 * scale, 1 * scale),
            blurRadius: 0,
          ),
        ],
      ),
    );
  }

  Widget _buildBlock(Color color, double scale) {
    return Container(
      width: 15 * scale,
      height: 12 * scale,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3.5 * scale),
        border: Border.all(color: AppColors.darkOutline, width: 1.5 * scale),
      ),
    );
  }
}
