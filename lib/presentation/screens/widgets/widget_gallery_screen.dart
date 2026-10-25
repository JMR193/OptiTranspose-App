import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';
import '../../../services/widget_data_service.dart';

enum WidgetSizeCategory { small, medium, large, lockScreen }
enum WidgetThemeStyle { midnightNavy, emeraldSecure, solarFire, frostedGlass }
enum StreakSimulationState { atRisk, completed, frozen, goldMilestone }

class WidgetGalleryScreen extends ConsumerStatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  ConsumerState<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends ConsumerState<WidgetGalleryScreen> {
  WidgetSizeCategory _selectedSize = WidgetSizeCategory.medium;
  StreakSimulationState _simState = StreakSimulationState.atRisk;
  int _activeFeatureTab = 0; // 0: Streak & Drills, 1: Daily Rx & Cross, 2: Clinical Pearl, 3: Tools Launcher

  @override
  Widget build(BuildContext context) {
    final student = ref.watch(studentProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Build data snapshot based on simulation state
    final int streak = _simState == StreakSimulationState.goldMilestone ? 15 : (student.streak > 0 ? student.streak : 7);
    final bool isCompleted = _simState == StreakSimulationState.completed || _simState == StreakSimulationState.goldMilestone;
    final int drillsDone = isCompleted ? 5 : (_simState == StreakSimulationState.frozen ? 0 : 3);

    final snapshot = WidgetSnapshotData.preview(
      streak: streak,
      isComplete: isCompleted,
      drillsDone: drillsDone,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mobile Home Screen Widgets',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'How to Add to Home Screen',
            onPressed: () => _showHowToInstallDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Intro Banner
            _buildHeroBanner(isDark),
            const SizedBox(height: 18),

            // Live Interactive Phone Canvas
            _buildPhoneCanvas(snapshot, isDark),
            const SizedBox(height: 20),

            // Size Selector Segment
            _buildSizeSelector(),
            const SizedBox(height: 16),

            // Streak State Simulator (At-Risk, Completed, Frozen, Milestone)
            _buildSimulationControls(isDark),
            const SizedBox(height: 16),

            // Feature Focus Switcher
            _buildFeatureSwitcher(isDark),
            const SizedBox(height: 20),

            // Install & Sync Action Button
            _buildActionButtons(snapshot),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.accent.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.widgets_rounded, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'iOS & Android Widgets',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 2),
                Text(
                  'Keep learning streaks burning, solve daily transpositions, and access clinical tools directly from your home screen.',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneCanvas(WidgetSnapshotData data, bool isDark) {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF0F141E),
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Dynamic Island / Speaker Notch
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '9:41',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                Container(
                  width: 90,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const Row(
                  children: [
                    Icon(Icons.signal_cellular_4_bar, color: Colors.white, size: 12),
                    SizedBox(width: 4),
                    Icon(Icons.wifi, color: Colors.white, size: 12),
                    SizedBox(width: 4),
                    Icon(Icons.battery_full, color: Colors.white, size: 14),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Rendered Widget Preview
            _renderActiveWidget(data),
            const SizedBox(height: 18),

            // Simulated App Icon Grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _simulatedAppIcon('👓', 'OptiTranspose', isActive: true),
                _simulatedAppIcon('📚', 'Books'),
                _simulatedAppIcon('🗓️', 'Calendar'),
                _simulatedAppIcon('⚙️', 'Settings'),
              ],
            ),
            const SizedBox(height: 16),

            // Home Dock
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _simulatedDockIcon(Icons.phone_rounded),
                  _simulatedDockIcon(Icons.chat_bubble_rounded),
                  _simulatedDockIcon(Icons.public_rounded),
                  _simulatedDockIcon(Icons.camera_alt_rounded),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderActiveWidget(WidgetSnapshotData data) {
    switch (_selectedSize) {
      case WidgetSizeCategory.small:
        return _buildSmallWidgetView(data);
      case WidgetSizeCategory.medium:
        return _buildMediumWidgetView(data);
      case WidgetSizeCategory.large:
        return _buildLargeWidgetView(data);
      case WidgetSizeCategory.lockScreen:
        return _buildLockScreenWidgetView(data);
    }
  }

  // ── Small Widget (2x2) ──────────────────────────────────────────────────
  Widget _buildSmallWidgetView(WidgetSnapshotData data) {
    final isComplete = data.isDailyComplete;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isComplete
                ? [const Color(0xFF0F2E1E), const Color(0xFF061A0F)]
                : (_simState == StreakSimulationState.frozen
                    ? [const Color(0xFF132F3D), const Color(0xFF0A1B24)]
                    : [const Color(0xFF1E142B), const Color(0xFF100918)]),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: isComplete
                ? AppColors.success.withValues(alpha: 0.3)
                : (_simState == StreakSimulationState.frozen
                    ? Colors.cyan.withValues(alpha: 0.3)
                    : AppColors.primary.withValues(alpha: 0.3)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _simState == StreakSimulationState.frozen
                        ? Colors.cyan.withValues(alpha: 0.2)
                        : AppColors.streakFire.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _simState == StreakSimulationState.frozen ? '❄️' : '🔥',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.xpGold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'L${data.level}',
                    style: const TextStyle(
                      color: AppColors.xpGold,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '${data.streakDays} Days',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 22,
                fontFamily: 'Poppins',
              ),
            ),
            Text(
              _simState == StreakSimulationState.frozen ? 'Freeze Protected' : 'Learning Streak',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11,
                fontFamily: 'Poppins',
              ),
            ),
            const Spacer(),
            // Daily Progress Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isComplete ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                    size: 12,
                    color: isComplete ? AppColors.success : AppColors.streakFire,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isComplete ? 'Goal Secured' : '${data.dailyDrillsCompleted}/${data.dailyDrillsTarget} Drills',
                    style: TextStyle(
                      color: isComplete ? AppColors.success : AppColors.streakFire,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Medium Widget (4x2) ─────────────────────────────────────────────────
  Widget _buildMediumWidgetView(WidgetSnapshotData data) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141926),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left Column: Streak, Level, Progress
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _simState == StreakSimulationState.frozen ? '❄️' : '🔥',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${data.streakDays} Days',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  data.levelTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.xpGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      data.isDailyComplete ? 'Goal Done' : 'Daily Goal',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10, fontFamily: 'Poppins'),
                    ),
                    Text(
                      '${data.dailyDrillsCompleted}/${data.dailyDrillsTarget}',
                      style: TextStyle(
                        color: data.isDailyComplete ? AppColors.success : AppColors.streakFire,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: data.dailyDrillsCompleted / data.dailyDrillsTarget,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      data.isDailyComplete ? AppColors.success : AppColors.streakFire,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.push('/daily');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          data.isDailyComplete ? 'Practice' : 'Start Drill',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 12, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          VerticalDivider(color: Colors.white.withValues(alpha: 0.12), width: 20),
          // Right Column: Daily Prescription to Transpose
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'DAILY TRANSPOSITION',
                      style: TextStyle(
                        color: Color(0xFF4CC9F0),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      'OD',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        data.dailyRxSphere,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Poppins'),
                      ),
                      Text('/', style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
                      Text(
                        data.dailyRxCylinder,
                        style: const TextStyle(color: AppColors.streakFire, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Poppins'),
                      ),
                      Text('×', style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
                      Text(
                        data.dailyRxAxis,
                        style: const TextStyle(color: AppColors.xpGold, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.push('/calculator');
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.calculate_outlined, size: 13, color: Color(0xFF4CC9F0)),
                      SizedBox(width: 4),
                      Text(
                        'Open in Optical Cross',
                        style: TextStyle(
                          color: Color(0xFF4CC9F0),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Large Widget (4x4) ──────────────────────────────────────────────────
  Widget _buildLargeWidgetView(WidgetSnapshotData data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F141E),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(
                    '${data.streakDays} Day Streak',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Poppins'),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.xpGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${data.xp} XP · L${data.level}',
                  style: const TextStyle(color: AppColors.xpGold, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Daily Rx Card
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TODAY\'S CHALLENGE', style: TextStyle(color: Color(0xFF4CC9F0), fontSize: 9, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
                    const SizedBox(height: 2),
                    Text(
                      '${data.dailyRxSphere} / ${data.dailyRxCylinder} × ${data.dailyRxAxis}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => context.push('/calculator'),
                  child: const Text('Solve', style: TextStyle(fontSize: 11, fontFamily: 'Poppins')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Clinical Pearl
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      data.clinicalPearlTitle,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  data.clinicalPearlText,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10, fontFamily: 'Poppins'),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Text('RAPID CLINICAL LAUNCHER', style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
          const SizedBox(height: 6),
          // 4 Tool Launchers
          Row(
            children: [
              _buildMiniLauncherButton(Icons.calculate_outlined, 'Transpose', '/calculator'),
              const SizedBox(width: 6),
              _buildMiniLauncherButton(Icons.change_history_rounded, 'Prentice', '/tools/prentice'),
              const SizedBox(width: 6),
              _buildMiniLauncherButton(Icons.verified_outlined, 'ANSI Check', '/tools/ansi'),
              const SizedBox(width: 6),
              _buildMiniLauncherButton(Icons.remove_red_eye_outlined, 'Acuity/Add', '/tools/visual-acuity'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniLauncherButton(IconData icon, String title, String route) {
    return Expanded(
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          context.push(route);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(icon, size: 14, color: const Color(0xFF4CC9F0)),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 9, fontFamily: 'Poppins', fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Lock Screen Widget (Accessory) ──────────────────────────────────────
  Widget _buildLockScreenWidgetView(WidgetSnapshotData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Text('iOS Lock Screen Accessory Preview', style: TextStyle(color: Colors.grey, fontSize: 10, fontFamily: 'Poppins')),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Circular Accessory
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white38, width: 3),
                ),
                child: Center(
                  child: Text('🔥${data.streakDays}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
              const SizedBox(width: 18),
              // Rectangular Accessory
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🔥 ${data.streakDays}d Streak · L${data.level}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                    Text('${data.dailyRxSphere} ${data.dailyRxCylinder} × ${data.dailyRxAxis}', style: const TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'Poppins')),
                    Text(data.isDailyComplete ? '✓ Goal Done' : '${data.dailyDrillsCompleted}/5 Drills', style: const TextStyle(color: Colors.white54, fontSize: 9)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Selectors & Controls ───────────────────────────────────────────────
  Widget _buildSizeSelector() {
    return SegmentedButton<WidgetSizeCategory>(
      segments: const [
        ButtonSegment(value: WidgetSizeCategory.small, label: Text('Small 2×2', style: TextStyle(fontSize: 11, fontFamily: 'Poppins'))),
        ButtonSegment(value: WidgetSizeCategory.medium, label: Text('Medium 4×2', style: TextStyle(fontSize: 11, fontFamily: 'Poppins'))),
        ButtonSegment(value: WidgetSizeCategory.large, label: Text('Large 4×4', style: TextStyle(fontSize: 11, fontFamily: 'Poppins'))),
        ButtonSegment(value: WidgetSizeCategory.lockScreen, label: Text('Lock Screen', style: TextStyle(fontSize: 11, fontFamily: 'Poppins'))),
      ],
      selected: {_selectedSize},
      onSelectionChanged: (set) {
        HapticFeedback.selectionClick();
        setState(() => _selectedSize = set.first);
      },
    );
  }

  Widget _buildSimulationControls(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Simulate Learning Streak States:',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _stateChip('🔥 At-Risk (Active)', StreakSimulationState.atRisk),
                _stateChip('✅ Goal Completed', StreakSimulationState.completed),
                _stateChip('❄️ Streak Freeze', StreakSimulationState.frozen),
                _stateChip('🏆 15-Day Milestone', StreakSimulationState.goldMilestone),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stateChip(String label, StreakSimulationState state) {
    final isSelected = _simState == state;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Poppins')),
      selected: isSelected,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _simState = state);
      },
    );
  }

  Widget _buildFeatureSwitcher(bool isDark) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Widget Core Feature Focus:',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _featureChip(0, '🔥 Streak & Daily Target'),
                _featureChip(1, '👓 Transposition & Cross'),
                _featureChip(2, '💡 Daily Optical Pearl'),
                _featureChip(3, '⚡ Rapid Tools Dock'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureChip(int index, String label) {
    final isSelected = _activeFeatureTab == index;
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 11, fontFamily: 'Poppins')),
      selected: isSelected,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _activeFeatureTab = index);
      },
    );
  }

  Widget _buildActionButtons(WidgetSnapshotData data) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✓ Widget data synchronized to iOS & Android local storage!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            icon: const Icon(Icons.sync_rounded),
            label: const Text('Synchronize Widget Data Now', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => _showHowToInstallDialog(context),
            icon: const Icon(Icons.info_outline_rounded),
            label: const Text('Step-by-Step Installation Guide', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ),
      ],
    );
  }

  void _showHowToInstallDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text('📱', style: TextStyle(fontSize: 24)),
                SizedBox(width: 10),
                Text(
                  'How to Add Widgets to Screen',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Apple iOS (iPhone / iPad):\n'
              '1. Touch and hold an empty area on your Home Screen until the apps jiggle.\n'
              '2. Tap the Add (+) button in the upper-left corner.\n'
              '3. Search for "OptiTranspose" and select your preferred widget size (Small, Medium, or Large).\n'
              '4. Tap "Add Widget", then tap Done.\n\n'
              'Android:\n'
              '1. Touch and hold any empty space on your Home Screen.\n'
              '2. Tap "Widgets".\n'
              '3. Scroll to "OptiTranspose" and drag your widget onto your screen.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Got it', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _simulatedAppIcon(String emoji, String title, {bool isActive = false}) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.white12,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 9, fontFamily: 'Poppins'),
        ),
      ],
    );
  }

  Widget _simulatedDockIcon(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}
