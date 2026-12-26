import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/components/schedule/schedule_setup_sheet.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/providers/onboarding_provider.dart';

/// 3-Step Interactive Onboarding Carousel with playful Memphis / Neo-Brutalist design.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _finishing = false;

  final List<
    ({
      String title,
      String subtitle,
      IconData icon,
      Color color,
      String badge,
      IconData badgeIcon,
    })
  >
  _pages = [
    (
      title: 'Your Schedule,\nMade Simple.',
      subtitle: 'Keep your classes, rooms, and times in one place.',
      icon: Icons.calendar_month_rounded,
      color: AppColors.coralOrange,
      badge: 'Welcome to iSked',
      badgeIcon: Icons.auto_awesome_rounded,
    ),
    (
      title: 'Snap a Photo of\nYour Schedule.',
      subtitle:
          'Pick a photo or screenshot, then review your classes before saving.',
      icon: Icons.camera_alt_rounded,
      color: AppColors.tealMint,
      badge: 'Quick photo scan',
      badgeIcon: Icons.document_scanner_rounded,
    ),
    (
      title: 'Reminders, Timer\n& Grades.',
      subtitle: 'Check upcoming classes, set reminders, and track your grades.',
      icon: Icons.widgets_rounded,
      color: AppColors.brightYellow,
      badge: 'Stay organized',
      badgeIcon: Icons.schedule_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding({String? destination = '/'}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final saved = await AppErrors.run(
      context,
      'save onboarding settings',
      () async {
        await ref
            .read(hasCompletedOnboardingProvider.notifier)
            .completeOnboarding();
        if (!mounted) return;
        await ref.read(contextualHintProvider.notifier).completeTour();
      },
    );
    if (mounted) setState(() => _finishing = false);
    if (saved && mounted && destination != null) {
      context.go(destination);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavy : AppColors.warmCream;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _finishing ? null : () => _finishOnboarding(),
            child: Text(
              'Skip',
              style: GoogleFonts.fredoka(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: mutedColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPaddingH,
                        vertical: 8,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Illustration container
                          Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(
                                color: outlineColor,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: outlineColor,
                                  offset: const Offset(4, 4),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: page.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: outlineColor,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: outlineColor,
                                      offset: const Offset(3, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  page.icon,
                                  size: 46,
                                  color: page.color == AppColors.brightYellow
                                      ? AppColors.darkOutline
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Badge with legit Icon
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: page.color.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: page.color, width: 1.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  page.badgeIcon,
                                  size: 14,
                                  color:
                                      isDark && page.color == AppColors.tealMint
                                      ? AppColors.tealMint
                                      : (isDark
                                            ? page.color
                                            : AppColors.darkOutline),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  page.badge,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        isDark &&
                                            page.color == AppColors.tealMint
                                        ? AppColors.tealMint
                                        : (isDark
                                              ? page.color
                                              : AppColors.darkOutline),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Title
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                              height: 1.15,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Subtitle
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              page.subtitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                color: mutedColor,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Navigation & Controls
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
              child: Column(
                children: [
                  // Dot Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 28 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.coralOrange
                              : outlineColor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: outlineColor, width: 1.5),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  if (_currentPage == _pages.length - 1) ...[
                    // Final page: Scan vs Manual
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _finishing
                            ? null
                            : () => _finishOnboarding(destination: '/import'),
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: Text(
                          _finishing ? 'Opening…' : 'Scan a Photo of My Schedule',
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coralOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: outlineColor, width: 2),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _finishing
                            ? null
                            : () async {
                                await _finishOnboarding(destination: null);
                                if (!context.mounted) return;
                                await showScheduleSetupSheet(
                                  context,
                                  initialType: 'ojt',
                                );
                                if (context.mounted) context.go('/');
                              },
                        icon: const Icon(Icons.work_outline_rounded),
                        label: Text(
                          'Set Up OJT / Internship',
                          style: GoogleFonts.fredoka(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              AppColors.tealMint.withValues(alpha: 0.2),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          side: BorderSide(color: outlineColor, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _finishing
                            ? null
                            : () => _finishOnboarding(destination: '/'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: outlineColor, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Explore App',
                          style: GoogleFonts.fredoka(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    // Next Page Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coralOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: outlineColor, width: 2),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
