import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/components/neo_brutalist/isked_logo.dart';

/// Animated onboarding splash screen with neo-brutalist Memphis design.
class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;
  late final AnimationController _shapesController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _titleSlide;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _subtitleSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _progressWidth;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();

    // Sequenced animation with swift, crisp timing (total 1.8s)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Floating pulse for logo glow
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Background shapes rotation
    _shapesController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 8000),
    )..repeat();

    // Logo: Scale in with elastic bounce (0.0 -> 0.4)
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOut),
      ),
    );

    // Title: Slide up + fade in (0.2 -> 0.5)
    _titleSlide = Tween<double>(begin: 25.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.45, curve: Curves.easeOut),
      ),
    );

    // Subtitle: Slide up + fade in (0.35 -> 0.6)
    _subtitleSlide = Tween<double>(begin: 18.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.35, 0.6, curve: Curves.easeOutCubic),
      ),
    );
    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.35, 0.55, curve: Curves.easeOut),
      ),
    );

    // Progress bar (0.35 -> 0.9)
    _progressWidth = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.35, 0.9, curve: Curves.easeInOutCubic),
      ),
    );

    _mainController.forward().then((_) {
      _finish();
    });
  }

  void _finish() {
    if (_isCompleted) return;
    _isCompleted = true;
    if (mounted) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _shapesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.deepNavy : AppColors.warmCream;
    final textColor = isDark ? AppColors.textDark : AppColors.text;

    return GestureDetector(
      onTap: _finish,
      child: Scaffold(
        backgroundColor: bgColor,
        body: Stack(
          children: [
            // Animated background shapes
            ..._buildBackgroundShapes(isDark),

            // Top right Skip button
            Positioned(
              top: 50,
              right: 20,
              child: SafeArea(
                child: TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _finish();
                  },
                  child: Text(
                    'Skip ➔',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),

            // Main centered content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo with glow pulse
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _mainController,
                      _pulseController,
                    ]),
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _logoScale.value,
                        child: Opacity(
                          opacity: _logoOpacity.value,
                          child: _buildLogo(isDark),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // App Title
                  AnimatedBuilder(
                    animation: _mainController,
                    builder: (context, _) {
                      return Transform.translate(
                        offset: Offset(0, _titleSlide.value),
                        child: Opacity(
                          opacity: _titleOpacity.value,
                          child: Text(
                            'iSked',
                            style: GoogleFonts.fredoka(
                              fontSize: 44,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                              letterSpacing: -1.0,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  // Subtitle
                  AnimatedBuilder(
                    animation: _mainController,
                    builder: (context, _) {
                      return Transform.translate(
                        offset: Offset(0, _subtitleSlide.value),
                        child: Opacity(
                          opacity: _subtitleOpacity.value,
                          child: Text(
                            'Classes & Internship / OJT Scheduler',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textColor.withValues(alpha: 0.65),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 36),

                  // Neo-Brutalist Progress Bar
                  AnimatedBuilder(
                    animation: _mainController,
                    builder: (context, _) {
                      return _buildProgressBar(isDark, textColor);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(bool isDark) {
    final pulseGlow = 0.2 + (_pulseController.value * 0.3);

    return IskedCalendarLogo(size: 96, hasGlow: true, glowIntensity: pulseGlow);
  }

  Widget _buildProgressBar(bool isDark, Color textColor) {
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return SizedBox(
      width: 200,
      child: Column(
        children: [
          Container(
            height: 14,
            decoration: BoxDecoration(
              color: isDark ? AppColors.deepNavySurface : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: outlineColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: outlineColor,
                  offset: const Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _progressWidth.value.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.coralOrange, AppColors.brightYellow],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Opacity(
            opacity: _subtitleOpacity.value,
            child: Text(
              'Loading your schedule...',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: textColor.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBackgroundShapes(bool isDark) {
    return [
      AnimatedBuilder(
        animation: _shapesController,
        builder: (context, _) {
          final rotation = _shapesController.value * 2 * pi;
          final shapeData = [
            _ShapeData(
              left: -30,
              top: 120,
              size: 80,
              color: AppColors.brightYellow,
              rotationOffset: 0,
            ),
            _ShapeData(
              right: -20,
              top: 200,
              size: 60,
              color: AppColors.tealMint,
              rotationOffset: pi / 3,
            ),
            _ShapeData(
              left: 40,
              bottom: 180,
              size: 50,
              color: AppColors.pinkRose,
              rotationOffset: pi / 6,
            ),
            _ShapeData(
              right: 60,
              bottom: 120,
              size: 70,
              color: AppColors.softBlue,
              rotationOffset: pi / 4,
            ),
            _ShapeData(
              left: 100,
              top: 60,
              size: 35,
              color: AppColors.coralOrange,
              rotationOffset: pi / 2,
            ),
            _ShapeData(
              right: 30,
              top: 80,
              size: 45,
              color: AppColors.lavenderPurple,
              rotationOffset: pi,
            ),
          ];

          return Stack(
            children: shapeData.map((data) {
              return Positioned(
                left: data.left,
                right: data.right,
                top: data.top,
                bottom: data.bottom,
                child: Opacity(
                  opacity: isDark ? 0.12 : 0.08,
                  child: Transform.rotate(
                    angle: rotation + data.rotationOffset,
                    child: Container(
                      width: data.size,
                      height: data.size,
                      decoration: BoxDecoration(
                        color: data.color,
                        borderRadius: data.size > 50
                            ? BorderRadius.circular(data.size * 0.2)
                            : null,
                        shape: data.size > 50
                            ? BoxShape.rectangle
                            : BoxShape.circle,
                        border: Border.all(
                          color:
                              (isDark
                                      ? AppColors.warmCream
                                      : AppColors.darkOutline)
                                  .withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    ];
  }
}

class _ShapeData {
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final double size;
  final Color color;
  final double rotationOffset;

  const _ShapeData({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
    required this.color,
    required this.rotationOffset,
  });
}
