import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/services/ai/local_ai_scanner_service.dart';

class ProcessingScreen extends StatefulWidget {
  final String imagePath;

  const ProcessingScreen({super.key, required this.imagePath});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  String _currentStep = 'Reading image…';
  String _currentStage = 'INITIALIZING_LOCAL_AI';
  double _progress = 0.15;
  bool _hasError = false;
  bool _cancelled = false;
  String _errorMessage = '';

  final _stages = const [
    ('INITIALIZING_LOCAL_AI', 'Prepare image'),
    ('NEURAL_SPATIAL_SCAN', 'Read text and layout'),
    ('SEMANTIC_ENTITY_EXTRACTION', 'Find classes and times'),
    ('CONFIDENCE_VERIFICATION', 'Check entries'),
  ];

  @override
  void initState() {
    super.initState();
    _processSchedule();
  }

  Future<void> _processSchedule() async {
    try {
      final localAiScanner = LocalAiScannerService();
      final extractionResult = await localAiScanner.scanSchedule(
        widget.imagePath,
        onProgress: (prog) {
          if (mounted && !_cancelled) {
            setState(() {
              _currentStage = prog.stage;
              _progress = prog.progress;
              _currentStep = prog.description;
            });
          }
        },
      );

      if (!mounted || _cancelled) return;

      // Navigate to Review Screen with full extraction results
      context.pushReplacement('/import/review', extra: extractionResult);
    } catch (e) {
      if (!mounted || _cancelled) return;
      setState(() {
        _hasError = true;
        _errorMessage = AppErrors.message(
          e,
          fallback: 'Could not scan this image. Try another photo.',
        );
        _progress = 1.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _cancelled = true;
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.deepNavy : AppColors.warmCream,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Scan schedule'),
          actions: [
            TextButton(
              onPressed: () {
                _cancelled = true;
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/import');
                }
              },
              child: Text(_hasError ? 'Back' : 'Cancel'),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_hasError) ...[
                    const SizedBox(height: 16),

                    // Neo-Brutalist Main AI Processing Container
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.cardRadius,
                        ),
                        border: Border.all(color: outlineColor, width: 1.0),
                      ),
                      child: Column(
                        children: [
                          // Glowing AI Icon
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.coralOrange,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: outlineColor,
                                width: 1.0,
                              ),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          Text(
                            'Scanning schedule',
                            style: GoogleFonts.fredoka(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Privacy & Offline Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.tealMint.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.tealMint,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.wifi_off_rounded,
                                  size: 12,
                                  color: AppColors.tealMint,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Processed on this device',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.tealMint
                                        : const Color(0xFF008970),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: _progress,
                              minHeight: 10,
                              backgroundColor: (isDark
                                  ? AppColors.darkOutlineSoft
                                  : AppColors.warmCream),
                              color: AppColors.coralOrange,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          Text(
                            _currentStep,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Steps Checklist
                          Column(
                            children: _stages.map((stage) {
                              final isCurrent = _currentStage == stage.$1;
                              final isPast =
                                  _stageIndex(_currentStage) >
                                  _stageIndex(stage.$1);

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: isPast
                                            ? AppColors.tealMint
                                            : (isCurrent
                                                  ? AppColors.coralOrange
                                                  : Colors.transparent),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isPast || isCurrent
                                              ? outlineColor
                                              : mutedColor.withValues(
                                                  alpha: 0.4,
                                                ),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: isPast
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 13,
                                              color: Colors.white,
                                            )
                                          : (isCurrent
                                                ? const Center(
                                                    child: SizedBox(
                                                      width: 8,
                                                      height: 8,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 1.5,
                                                            color: Colors.white,
                                                          ),
                                                    ),
                                                  )
                                                : null),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        stage.$2,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: isPast || isCurrent
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: isPast || isCurrent
                                              ? textColor
                                              : mutedColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                  ] else ...[
                    // Error State
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.cardRadius,
                        ),
                        border: Border.all(color: AppColors.danger, width: 1.0),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 54,
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Could not scan image',
                            style: GoogleFonts.fredoka(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _errorMessage,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => context.go('/import'),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Choose another photo'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.coralOrange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => context.go('/event/new'),
                              icon: const Icon(Icons.edit_calendar_rounded),
                              label: const Text('Add classes manually'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _stageIndex(String stage) {
    switch (stage) {
      case 'INITIALIZING_LOCAL_AI':
        return 0;
      case 'NEURAL_SPATIAL_SCAN':
        return 1;
      case 'SEMANTIC_ENTITY_EXTRACTION':
        return 2;
      case 'CONFIDENCE_VERIFICATION':
        return 3;
      case 'COMPLETE':
        return 4;
      default:
        return 0;
    }
  }
}
