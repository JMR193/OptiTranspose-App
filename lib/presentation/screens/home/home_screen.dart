import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/bouncing_tap_widget.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final student = ref.watch(studentProvider);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // ─── Samsung One UI Viewing Area Header ────────────────────────
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [const Color(0xFF0F2B38), AppColors.surfaceDark]
                      : [AppColors.primary, AppColors.primaryLight],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // User Status Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🎓', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 6),
                            Text(
                              'Lv. ${student.level} · ${student.levelTitle}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Streak Flame Badge (One UI pill)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.streakFire.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.streakFire.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 14)),
                                const SizedBox(width: 6),
                                Text(
                                  '${student.streak} Day Streak',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Quick Theme Toggle
                          BouncingTapWidget(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              final nextMode = isDark ? ThemeMode.light : ThemeMode.dark;
                              ref.read(settingsProvider.notifier).setThemeMode(nextMode);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              child: Icon(
                                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Settings Button
                          BouncingTapWidget(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              context.push('/settings');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              child: const Icon(
                                Icons.settings_outlined,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Good day, ${student.name}',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white70,
                      fontFamily: 'Poppins',
                      letterSpacing: 0.3,
                    ),
                  ),
                  const Text(
                    'OptiTranspose',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Master spectacle & toric transposition 100% offline',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── One UI Interaction Area (Lower 2/3 Thumb Zone) ─────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Daily Challenge Hero Card (Apple Squircle + Tactile Touch)
                  _buildDailyChallengeCard(context, isDark, student),
                  const SizedBox(height: 16),

                  // Speed Challenge Game Levels Banner
                  _buildSpeedDrillBanner(context, isDark),
                  const SizedBox(height: 24),

                  // Section Title
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      'Core Optical Tools',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4-Tile Tool Grid with Bouncing Tap
                  _buildToolGrid(context, isDark),
                  const SizedBox(height: 24),

                  // Section Title: Advanced Clinical Tools & Nomograms
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      'Advanced Clinical Tools & Nomograms',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildAdvancedToolGrid(context, isDark),
                  const SizedBox(height: 24),

                  // Mobile Home Screen Widgets Hub Card
                  _buildWidgetHubCard(context, isDark, student),
                  const SizedBox(height: 24),

                  // OptiBot Clinical Tip Card
                  _buildClinicalTipCard(context, isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyChallengeCard(BuildContext context, bool isDark, StudentProfile student) {
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final isDoneToday = student.lastActiveDate == today;

    return BouncingTapWidget(
      onTap: () => context.push('/daily'),
      scaleFactor: 0.97,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF22283A), const Color(0xFF181C2C)]
                : [Colors.white, const Color(0xFFF3F7FA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: isDark ? Colors.white12 : AppColors.primary.withValues(alpha: 0.12),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isDoneToday ? AppColors.success : AppColors.accent).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isDoneToday ? Icons.check_circle_rounded : Icons.flash_on_rounded,
                    color: isDoneToday ? AppColors.success : AppColors.accent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDoneToday ? 'Daily Workout Completed!' : 'Daily Optical Workout',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        isDoneToday
                            ? 'Great job! Streak maintained 🔥'
                            : '6 clinical practice questions',
                        style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isDoneToday ? AppColors.success : AppColors.xpGold).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isDoneToday ? 'Claimed' : '+90 XP',
                    style: TextStyle(
                      color: isDoneToday ? AppColors.success : const Color(0xFFB8860B),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: isDoneToday ? 1.0 : 0.0,
                minHeight: 8,
                backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(isDoneToday ? AppColors.success : AppColors.accent),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isDoneToday ? 'All tasks finished today' : 'Ready to start',
                  style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Poppins'),
                ),
                Row(
                  children: [
                    Text(
                      isDoneToday ? 'Review' : 'Start Now',
                      style: TextStyle(
                        color: isDark ? AppColors.accentLight : AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: isDark ? AppColors.accentLight : AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedDrillBanner(BuildContext context, bool isDark) {
    return BouncingTapWidget(
      onTap: () => context.push('/quiz/speed-challenge'),
      scaleFactor: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E3C72), const Color(0xFF2A5298)]
                : [const Color(0xFF0D47A1), const Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1976D2).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Text('⚡', style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Speed Drill & Game Levels',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(
                    '5 Levels · 60s Countdown · Socratic Feedback',
                    style: TextStyle(
                      color: Colors.white70,
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildToolGrid(BuildContext context, bool isDark) {
    final tools = [
      (
        'Calculator',
        '7 transposition modes',
        Icons.calculate_rounded,
        const Color(0xFF007AFF), // Apple Blue
        '/calculator'
      ),
      (
        'Learn & Guides',
        'Optical cross lessons',
        Icons.menu_book_rounded,
        const Color(0xFF34C759), // Apple Green
        '/learn'
      ),
      (
        'Practice Quiz',
        'MCQ & timed tests',
        Icons.quiz_rounded,
        const Color(0xFFFF9500), // Apple Orange
        '/quiz'
      ),
      (
        'Clinical Cases',
        '15 real-world clinical cases',
        Icons.medical_services_rounded,
        const Color(0xFFAF52DE), // Apple Purple
        '/cases'
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.15,
      children: tools.map((t) {
        return BouncingTapWidget(
          onTap: () => context.push(t.$5),
          scaleFactor: 0.95,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: isDark ? const Color(0xFF1E2235) : Colors.white,
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: t.$4.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(t.$3, color: t.$4, size: 26),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.$1,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.$2,
                      style: const TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAdvancedToolGrid(BuildContext context, bool isDark) {
    final advancedTools = [
      (
        "Prentice's Rule",
        'Induced prism & decentration',
        Icons.change_history_rounded,
        const Color(0xFF00C7BE), // Apple Teal
        '/tools/prentice',
      ),
      (
        'ANSI Z80.1 Lab',
        'Tolerance & compliance audit',
        Icons.verified_outlined,
        const Color(0xFFFF2D55), // Apple Rose
        '/tools/ansi',
      ),
      (
        'Visual Acuity',
        'Snellen, logMAR & ETDRS',
        Icons.visibility_rounded,
        const Color(0xFF5856D6), // Apple Indigo
        '/tools/visual-acuity',
      ),
      (
        'Accommodation & Add',
        'Hofstetter & reading reserve',
        Icons.auto_stories_rounded,
        const Color(0xFFFF9500), // Apple Orange
        '/tools/accommodation',
      ),
      (
        'Binocular AC/A',
        'Heterophoria & gradient',
        Icons.compare_arrows_rounded,
        const Color(0xFF34C759), // Apple Green
        '/tools/ac-a-ratio',
      ),
      (
        'IOP & CCT Nomograms',
        'Ehlers, Dresden & OHTS',
        Icons.remove_red_eye_rounded,
        const Color(0xFF007AFF), // Apple Blue
        '/tools/iop-cct',
      ),
      (
        'Clinical Acronyms',
        '150+ optometry short forms',
        Icons.spellcheck_rounded,
        const Color(0xFFAF52DE), // Apple Purple
        '/tools/abbreviations',
      ),
      (
        'Refraction Protocols',
        'Fogging, JCC & Duochrome',
        Icons.psychology_alt_rounded,
        const Color(0xFFFF9500), // Apple Orange
        '/learn/lesson/subjective_refraction',
      ),
      (
        'K Readings & Variation',
        'WTR/ATR, Javal & ectasia risk',
        Icons.radar_rounded,
        const Color(0xFF00C7BE), // Apple Teal
        '/tools/keratometry',
      ),
      (
        'Rx Guide & Glossary',
        'How to read Rx & optical terms',
        Icons.menu_book_outlined,
        const Color(0xFF5856D6), // Apple Indigo
        '/tools/optical-glossary',
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.15,
      children: advancedTools.map((tool) {
        return BouncingTapWidget(
          onTap: () => context.push(tool.$5),
          scaleFactor: 0.95,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: isDark ? const Color(0xFF1E2235) : Colors.white,
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tool.$4.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(tool.$3, color: tool.$4, size: 24),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool.$1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tool.$2,
                      style: const TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildClinicalTipCard(BuildContext context, bool isDark) {
    const pearlText = 'When moving a plus lens closer to the eye (vertex reduction), it loses effective power and requires more plus. A minus lens gains effective power and requires less minus!';

    return BouncingTapWidget(
      scaleFactor: 0.97,
      onTap: () {
        context.push(
          '/optibot',
          extra: {'initialPrompt': 'Explain this clinical pearl in detail: $pearlText'},
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.08),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text('💡', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Clinical Pearl of the Day',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 12, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        'Tap to Learn',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              '“$pearlText”',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                fontStyle: FontStyle.italic,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                '— OptiBot Socratic Tutor',
                style: TextStyle(fontSize: 11, color: Colors.grey, fontFamily: 'Poppins'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWidgetHubCard(BuildContext context, bool isDark, StudentProfile student) {
    return BouncingTapWidget(
      onTap: () => context.push('/widgets'),
      scaleFactor: 0.97,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF162032), const Color(0xFF0E1420)]
                : [const Color(0xFFE8F1FF), const Color(0xFFF0F5FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.widgets_rounded, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Home Screen Widgets',
                        style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.xpGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'iOS & Android',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.xpGold, fontFamily: 'Poppins'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Track your ${student.streak}d streak & launch optics tools at a glance.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// ─── Apple Frosted Glass + Samsung One UI Navigation Scaffold ─────────────────

class HomeScreen extends StatefulWidget {
  final Widget child;
  const HomeScreen({super.key, required this.child});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const _routes = ['/home', '/calculator', '/learn', '/quiz', '/progress'];

  final _tabs = const [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.calculate_outlined, Icons.calculate_rounded, 'Calculator'),
    (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Learn'),
    (Icons.quiz_outlined, Icons.quiz_rounded, 'Quiz'),
    (Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Progress'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = GoRouterState.of(context).uri.toString();
    final activeIndex = _routes.indexWhere((r) => location == r || location.startsWith('$r/'));
    final selectedIndex = activeIndex >= 0 ? activeIndex : _selectedIndex;

    return Scaffold(
      extendBody: true,
      body: widget.child,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xDD181B2B)
                    : Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark ? Colors.white12 : AppColors.primary.withValues(alpha: 0.15),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_tabs.length, (index) {
                  final isSelected = selectedIndex == index;
                  final item = _tabs[index];
                  return BouncingTapWidget(
                    scaleFactor: 0.90,
                    hapticType: HapticFeedbackType.selection,
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      context.go(_routes[index]);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                ? AppColors.primaryLight.withValues(alpha: 0.25)
                                : AppColors.primary.withValues(alpha: 0.12))
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSelected ? item.$2 : item.$1,
                            size: 22,
                            color: isSelected
                                ? (isDark ? AppColors.accentLight : AppColors.primary)
                                : Colors.grey,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$3,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected
                                  ? (isDark ? AppColors.accentLight : AppColors.primary)
                                  : Colors.grey,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 74),
        child: BouncingTapWidget(
          onTap: () => context.push('/optibot'),
          scaleFactor: 0.92,
          hapticType: HapticFeedbackType.medium,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.psychology, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Ask OptiBot',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
