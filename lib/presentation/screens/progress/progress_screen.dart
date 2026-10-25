import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final student = ref.watch(studentProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 19)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          _levelCard(student, isDark),
          const SizedBox(height: 16),
          _streakCard(student, isDark),
          const SizedBox(height: 16),
          _accuracyCard(student, isDark),
          const SizedBox(height: 16),
          _badgesCard(context, student, isDark),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _levelCard(StudentProfile student, bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.xpGold.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star_rounded, color: AppColors.xpGold, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level ${student.level} — ${student.levelTitle}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        student.name,
                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey[600], fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${student.xp} XP Earned',
                  style: const TextStyle(fontFamily: 'Poppins', color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  'Target: ${student.nextLevelXp} XP',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: isDark ? Colors.white54 : Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: student.levelProgress,
                minHeight: 12,
                backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _streakCard(StudentProfile student, bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.streakFire.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text('🔥', style: TextStyle(fontSize: 34)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${student.streak} Day Active Streak!',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins', color: AppColors.streakFire),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Consistency builds optical intuition. Keep it going tomorrow!',
                    style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey[600], fontFamily: 'Poppins'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accuracyCard(StudentProfile student, bool isDark) {
    final pct = (student.accuracyRate * 100).round();

    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Clinical Performance & Accuracy', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _metricItem('${student.totalAttempted}', 'Attempts', AppColors.primary, isDark),
                _metricItem('${student.totalCorrect}', 'Correct', AppColors.success, isDark),
                _metricItem('$pct%', 'Accuracy', AppColors.accent, isDark),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: student.accuracyRate,
                minHeight: 10,
                backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricItem(String value, String label, Color color, bool isDark) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color, fontFamily: 'Poppins')),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey[600], fontFamily: 'Poppins')),
      ],
    );
  }

  Widget _badgesCard(BuildContext context, StudentProfile student, bool isDark) {
    final allBadges = [
      ('🔬', 'first_rx', 'First Transpose', 'Completed first transposition'),
      ('🔥', 'streak_3', '3-Day Fire', 'Maintained 3-day streak'),
      ('⚡', 'streak_7', 'Week Warrior', 'Maintained 7-day streak'),
      ('🎯', 'ten_correct', 'Sharp Shooter', 'Answered 10 correctly'),
      ('🏆', 'xp_1000', '1K Champion', 'Accumulated 1,000 XP'),
      ('🌀', 'toric_tamer', 'Toric Tamer', 'Mastered toric lenses'),
    ];

    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Clinical Achievements & Badges', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: allBadges.map((b) {
                final unlocked = student.badges.contains(b.$2);
                return _badgeTile(
                  context,
                  b.$1,
                  b.$3,
                  b.$4,
                  unlocked,
                  isDark,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badgeTile(
    BuildContext context,
    String emoji,
    String name,
    String description,
    bool unlocked,
    bool isDark,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          _showBadgeDetailModal(context, emoji, name, description, unlocked, isDark);
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: unlocked
                ? AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.08)
                : (isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: unlocked ? AppColors.primary.withValues(alpha: 0.35) : (isDark ? Colors.white12 : Colors.grey.shade300),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: TextStyle(fontSize: 28, color: unlocked ? null : Colors.grey)),
              const SizedBox(height: 4),
              if (!unlocked)
                const Icon(Icons.lock_outline_rounded, size: 14, color: Colors.grey)
              else
                const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.success),
              const SizedBox(height: 4),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Poppins',
                  fontWeight: unlocked ? FontWeight.w600 : FontWeight.normal,
                  color: unlocked ? (isDark ? Colors.white : AppColors.primary) : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBadgeDetailModal(
    BuildContext context,
    String emoji,
    String name,
    String description,
    bool unlocked,
    bool isDark,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: unlocked
                    ? AppColors.xpGold.withValues(alpha: 0.18)
                    : Colors.grey.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: unlocked
                    ? AppColors.success.withValues(alpha: 0.12)
                    : Colors.grey.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                unlocked ? '✓ UNLOCKED ACHIEVEMENT' : '🔒 LOCKED MILESTONE',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: unlocked ? AppColors.success : Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Got it', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
