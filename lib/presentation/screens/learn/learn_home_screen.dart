import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/bouncing_tap_widget.dart';

class LearnHomeScreen extends StatelessWidget {
  const LearnHomeScreen({super.key});

  static const _topics = [
    {
      'id': 'simple',
      'title': 'Simple Transposition',
      'subtitle': 'Plus ↔ Minus cylinder conversion',
      'icon': Icons.swap_horiz,
      'color': AppColors.primary,
      'duration': '8 min',
      'difficulty': 'Beginner',
      'tag': 'Core Rx',
    },
    {
      'id': 'se',
      'title': 'Spherical Equivalent',
      'subtitle': 'SE = Sphere + Cyl/2',
      'icon': Icons.radio_button_unchecked,
      'color': AppColors.accent,
      'duration': '5 min',
      'difficulty': 'Beginner',
      'tag': 'Circle of Least Confusion',
    },
    {
      'id': 'optical_cross',
      'title': 'Optical Cross Diagrams',
      'subtitle': 'Visualise power in each meridian',
      'icon': Icons.add,
      'color': AppColors.success,
      'duration': '6 min',
      'difficulty': 'Beginner',
      'tag': 'Meridian Analysis',
    },
    {
      'id': 'axis_rule',
      'title': 'The Axis ±90° Rule',
      'subtitle': 'Why and how the axis rotates',
      'icon': Icons.rotate_90_degrees_cw,
      'color': AppColors.warning,
      'duration': '5 min',
      'difficulty': 'Beginner',
      'tag': 'Rotation Law',
    },
    {
      'id': 'vertex',
      'title': 'Vertex Distance',
      'subtitle': 'F₂ = F₁ / (1 − d·F₁)',
      'icon': Icons.straighten,
      'color': AppColors.primaryLight,
      'duration': '7 min',
      'difficulty': 'Intermediate',
      'tag': 'Effective Power',
    },
    {
      'id': 'toric',
      'title': 'Toric Transposition',
      'subtitle': 'Surface form for lens labs',
      'icon': Icons.lens_outlined,
      'color': AppColors.levelBadge,
      'duration': '10 min',
      'difficulty': 'Intermediate',
      'tag': 'Base Curve & Cross',
    },
    {
      'id': 'oblique',
      'title': 'Oblique Cylinders',
      'subtitle': 'Dₜ = Ds + Dc × sin²(θ)',
      'icon': Icons.timeline,
      'color': AppColors.streakFire,
      'duration': '12 min',
      'difficulty': 'Advanced',
      'tag': 'Oblique Power',
    },
    {
      'id': 'clinical',
      'title': 'Clinical Significance',
      'subtitle': 'Why accuracy matters for patients',
      'icon': Icons.local_hospital_outlined,
      'color': AppColors.error,
      'duration': '6 min',
      'difficulty': 'All Levels',
      'tag': 'Patient Outcomes',
    },
    {
      'id': 'va_6_6',
      'title': '6/6 & Visual Acuity Decoded',
      'subtitle': '5-minute arc, MAR & pinhole physics',
      'icon': Icons.remove_red_eye_outlined,
      'color': Color(0xFF5856D6),
      'duration': '8 min',
      'difficulty': 'Beginner',
      'tag': 'Acuity Physics',
    },
    {
      'id': 'subjective_refraction',
      'title': 'Subjective Refraction Protocol',
      'subtitle': 'Fogging, JCC & Duochrome RAM-GAP',
      'icon': Icons.psychology_alt_outlined,
      'color': Color(0xFFFF9500),
      'duration': '12 min',
      'difficulty': 'Core Clinical',
      'tag': 'Refraction Workflow',
    },
    {
      'id': 'binocular_balancing',
      'title': 'Binocular Balancing',
      'subtitle': 'von Graefe prism dissociation',
      'icon': Icons.compare_arrows_rounded,
      'color': Color(0xFF00C7BE),
      'duration': '8 min',
      'difficulty': 'Intermediate',
      'tag': 'Vergence Equalization',
    },
    {
      'id': 'presbyopia_near',
      'title': 'Presbyopia & Reading Add',
      'subtitle': 'Hofstetter, FCC grid & NRA/PRA',
      'icon': Icons.auto_stories_outlined,
      'color': Color(0xFF34C759),
      'duration': '10 min',
      'difficulty': 'Intermediate',
      'tag': 'Near Accommodation',
    },
    {
      'id': 'streak_retinoscopy',
      'title': 'Streak Retinoscopy Optics',
      'subtitle': 'Reflex, neutralization & working distance',
      'icon': Icons.flash_on_outlined,
      'color': Color(0xFF007AFF),
      'duration': '12 min',
      'difficulty': 'Advanced',
      'tag': 'Objective Refraction',
    },
    {
      'id': 'instruments_master',
      'title': 'Ophthalmic Instruments',
      'subtitle': 'Phoropter dials, Lensometry & Slit Lamp',
      'icon': Icons.precision_manufacturing_outlined,
      'color': Color(0xFFAF52DE),
      'duration': '10 min',
      'difficulty': 'Clinical Lab',
      'tag': 'Diagnostic Hardware',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Learning Centre',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 19),
        ),
        elevation: 0,
        actions: [
          BouncingTapWidget(
            hapticType: HapticFeedbackType.light,
            onTap: () => context.push('/learn/lesson/formulas'),
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book_rounded, size: 16, color: Colors.white),
                  SizedBox(width: 5),
                  Text(
                    'Formulas',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          _buildOneUIHeader(isDark),
          const SizedBox(height: 14),
          _buildAbbreviationsBanner(context, isDark),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Optical Curricula',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_topics.length} Lessons',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),
          ..._topics.asMap().entries.map((e) => _buildTopicCard(context, e.key + 1, e.value, isDark)),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildOneUIHeader(bool isDark) {
    return Card(
      elevation: isDark ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      color: isDark ? AppColors.primary.withValues(alpha: 0.1) : const Color(0xFFE8F5E9).withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Learn with OptiBot',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Master ophthalmic optics step-by-step',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Colors.black.withValues(alpha: 0.25) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: [
                  _bulletPoint('Step-by-step mathematical breakdown for every formula', isDark),
                  const SizedBox(height: 8),
                  _bulletPoint('Dynamic interactive Optical Cross diagrams with dual meridians', isDark),
                  const SizedBox(height: 8),
                  _bulletPoint('Socratic guidance with OptiBot offline clinical hints', isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bulletPoint(String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(Icons.check_circle_rounded, size: 14, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Poppins',
              color: isDark ? Colors.white70 : Colors.black87,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopicCard(BuildContext context, int index, Map<String, Object> topic, bool isDark) {
    final color = topic['color'] as Color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BouncingTapWidget(
        hapticType: HapticFeedbackType.light,
        scaleFactor: 0.98,
        onTap: () => context.push('/learn/lesson/${topic['id']}'),
        child: Card(
          elevation: isDark ? 0 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Icon(topic['icon'] as IconData, color: color, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Lesson $index',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white60 : Colors.grey[700],
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              topic['tag'] as String,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: color,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        topic['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        topic['subtitle'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _tag(topic['duration'] as String, Icons.schedule_rounded, isDark ? Colors.white60 : Colors.grey[600]!),
                          const SizedBox(width: 10),
                          _tag(topic['difficulty'] as String, Icons.trending_up_rounded, color),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: isDark ? Colors.white54 : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAbbreviationsBanner(BuildContext context, bool isDark) {
    return BouncingTapWidget(
      onTap: () => context.push('/tools/abbreviations'),
      scaleFactor: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF3B1C54), const Color(0xFF231132)]
                : [const Color(0xFFAF52DE), const Color(0xFF8E3EB8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFAF52DE).withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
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
              child: const Icon(Icons.spellcheck_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clinical Abbreviations Dictionary',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '150+ Short Forms & Acronyms with Interactive Flashcards',
                    style: TextStyle(
                      color: Colors.white70,
                      fontFamily: 'Poppins',
                      fontSize: 11,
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

  Widget _tag(String text, IconData icon, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }
}
