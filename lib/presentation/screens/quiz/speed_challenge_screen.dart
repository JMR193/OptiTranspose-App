import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/prescription_generator.dart';
import '../../providers/student_provider.dart';
import '../../widgets/bouncing_tap_widget.dart';

/// Gamified Speed Challenge & 5-Level Optometry Master Drill
class SpeedChallengeScreen extends ConsumerStatefulWidget {
  final int initialLevel;
  const SpeedChallengeScreen({super.key, this.initialLevel = 1});

  @override
  ConsumerState<SpeedChallengeScreen> createState() => _SpeedChallengeScreenState();
}

class _SpeedChallengeScreenState extends ConsumerState<SpeedChallengeScreen> {
  late int _selectedLevel;
  late OptiGameQuestion _currentQuestion;

  // Timed challenge state
  Timer? _timer;
  int _secondsRemaining = 60;
  final int _roundDuration = 60;
  bool _isPlaying = false;

  // Stats
  int _score = 0;
  int _streak = 0;
  int _maxStreak = 0;
  int _correctCount = 0;
  int _totalAttempted = 0;
  int _xpAccumulated = 0;

  // Answer state
  String? _selectedOption;
  bool _submitted = false;
  bool _isAnswerCorrect = false;

  // Direct input controller
  final _directInputCtrl = TextEditingController();
  bool _isDirectInputMode = false;

  // Level configuration
  static const _levels = [
    {'level': 1, 'name': 'Novice', 'title': 'Lensmeter Apprentice', 'icon': '👓', 'desc': 'Flat 90/180° transposition'},
    {'level': 2, 'name': 'Fellow', 'title': 'Corneal Topographer', 'icon': '🔬', 'desc': 'Oblique axes & WTR/ATR astigmatism'},
    {'level': 3, 'name': 'Surgeon', 'title': 'Toric Surfacing Master', 'icon': '⚙️', 'desc': 'Spherical equivalent & base curves'},
    {'level': 4, 'name': 'Expert', 'title': 'Refractive Specialist', 'icon': '👁️', 'desc': 'Back Vertex Distance (BVD)'},
    {'level': 5, 'name': 'Professor', 'title': 'Master Professor of Optics', 'icon': '🎓', 'desc': 'Prentice induced prism vectors'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.initialLevel.clamp(1, 5);
    _nextQuestion();
    _startRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _directInputCtrl.dispose();
    super.dispose();
  }

  void _startRound() {
    _timer?.cancel();
    setState(() {
      _isPlaying = true;
      _secondsRemaining = _roundDuration;
      _score = 0;
      _streak = 0;
      _maxStreak = 0;
      _correctCount = 0;
      _totalAttempted = 0;
      _xpAccumulated = 0;
      _submitted = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _isPlaying = false;
        });
        _showRoundSummaryDialog();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentQuestion = PrescriptionGenerator.generateLevelQuestion(_selectedLevel);
      _submitted = false;
      _selectedOption = null;
      _directInputCtrl.clear();
    });
  }

  double get _comboMultiplier {
    if (_streak >= 5) return 3.0;
    if (_streak >= 3) return 2.0;
    if (_streak >= 2) return 1.5;
    return 1.0;
  }

  void _handleOptionSelected(String option) {
    if (_submitted || !_isPlaying) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _selectedOption = option;
      _submitted = true;
    });
    _evaluateAnswer(option);
  }

  void _handleDirectSubmit() {
    if (_submitted || !_isPlaying) return;
    final text = _directInputCtrl.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _selectedOption = text;
      _submitted = true;
    });
    _evaluateAnswer(text);
  }

  void _evaluateAnswer(String userAns) {
    _totalAttempted++;
    final cleanUser = userAns.toLowerCase().replaceAll(' ', '').replaceAll('−', '-').replaceAll('°', '');
    final cleanCorrect = _currentQuestion.correctAnswer.toLowerCase().replaceAll(' ', '').replaceAll('−', '-').replaceAll('°', '');

    final isCorrect = cleanUser == cleanCorrect;

    final baseReward = 20 * _selectedLevel;
    final earnedXp = isCorrect ? (baseReward * _comboMultiplier).round() : 5;

    setState(() {
      _isAnswerCorrect = isCorrect;
      if (isCorrect) {
        _streak++;
        if (_streak > _maxStreak) _maxStreak = _streak;
        _correctCount++;
        _score += (100 * _comboMultiplier).round();
        _xpAccumulated += earnedXp;
        // Bonus time for streak
        if (_streak % 3 == 0 && _secondsRemaining > 0) {
          _secondsRemaining = (_secondsRemaining + 3).clamp(0, _roundDuration);
        }
      } else {
        _streak = 0;
      }
    });

    // Award real student profile progress
    ref.read(studentProvider.notifier).recordAttempt(
      isCorrect: isCorrect,
      xpReward: earnedXp,
      topic: 'level_$_selectedLevel',
      mode: 'speed_drill',
    );
  }

  void _showRoundSummaryDialog() {
    final accuracy = _totalAttempted > 0 ? (_correctCount / _totalAttempted * 100).round() : 0;
    String rank;
    Color rankColor;
    if (accuracy >= 90 && _correctCount >= 8) {
      rank = 'S-RANK MASTER';
      rankColor = AppColors.xpGold;
    } else if (accuracy >= 75) {
      rank = 'A-RANK SCHOLAR';
      rankColor = AppColors.success;
    } else if (accuracy >= 50) {
      rank = 'B-RANK PRACTITIONER';
      rankColor = AppColors.primary;
    } else {
      rank = 'C-RANK APPRENTICE';
      rankColor = AppColors.warning;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: rankColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Text(
                rank.startsWith('S') ? '🏆' : (rank.startsWith('A') ? '🎖️' : '📜'),
                style: const TextStyle(fontSize: 42),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              rank,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: rankColor,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Speed Drill Completed!',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _buildSummaryRow('Final Score', '$_score pts'),
                  const Divider(height: 16),
                  _buildSummaryRow('Correct / Total', '$_correctCount / $_totalAttempted ($accuracy%)'),
                  const Divider(height: 16),
                  _buildSummaryRow('Max Combo Streak', '$_maxStreak 🔥'),
                  const Divider(height: 16),
                  _buildSummaryRow('Clinical XP Earned', '+$_xpAccumulated XP', isHighlight: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Exit Hub', style: TextStyle(fontFamily: 'Poppins')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _startRound();
                      _nextQuestion();
                    },
                    child: const Text('Play Again', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String val, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
        Text(
          val,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isHighlight ? AppColors.xpGold : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timerRatio = _secondsRemaining / _roundDuration;
    final timerColor = _secondsRemaining <= 10
        ? AppColors.error
        : (_secondsRemaining <= 25 ? AppColors.warning : AppColors.streakFire);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Professor\'s Speed Challenge',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 18),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isDirectInputMode ? Icons.list_rounded : Icons.dialpad_rounded),
            tooltip: _isDirectInputMode ? 'Switch to Multiple Choice' : 'Switch to Direct Keypad',
            onPressed: () {
              setState(() => _isDirectInputMode = !_isDirectInputMode);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Level Selector Carousel
            _buildLevelSelector(),
            const SizedBox(height: 14),

            // HUD / Stat Bar (Timer, Score, Streak, Multiplier)
            _buildHudCard(timerRatio, timerColor),
            const SizedBox(height: 18),

            // Question Box
            _buildQuestionCard(isDark),
            const SizedBox(height: 18),

            // Answer Input: Rapid Choices or Direct Diopter Pad
            if (!_submitted)
              _isDirectInputMode ? _buildDirectInputView() : _buildRapidOptionsGrid()
            else
              _buildFeedbackCard(isDark),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelSelector() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _levels.length,
        itemBuilder: (ctx, i) {
          final lvl = _levels[i];
          final lvlNum = lvl['level'] as int;
          final isSelected = _selectedLevel == lvlNum;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              avatar: Text(lvl['icon'] as String, style: const TextStyle(fontSize: 14)),
              label: Text(
                'L$lvlNum · ${lvl['name']}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              onSelected: (selected) {
                if (selected && _selectedLevel != lvlNum) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedLevel = lvlNum;
                    _nextQuestion();
                  });
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildHudCard(double timerRatio, Color timerColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Timer indicator
              Row(
                children: [
                  Icon(Icons.timer_outlined, size: 20, color: timerColor),
                  const SizedBox(width: 6),
                  Text(
                    '$_secondsRemaining s',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: timerColor,
                    ),
                  ),
                ],
              ),
              // Combo streak multiplier badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _streak >= 2
                        ? [AppColors.streakFire, AppColors.xpGold]
                        : [Colors.grey.shade400, Colors.grey.shade600],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      '${_comboMultiplier}x COMBO',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // Score
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('SCORE', style: TextStyle(fontSize: 10, fontFamily: 'Poppins', color: Colors.grey)),
                  Text(
                    '$_score',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: timerRatio,
              minHeight: 6,
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(timerColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(bool isDark) {
    return Card(
      elevation: isDark ? 0 : 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.white12 : AppColors.primary.withValues(alpha: 0.18),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Level $_selectedLevel · ${_currentQuestion.levelTitle}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Text(
                  '${_correctCount + 1}/$_totalAttempted',
                  style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Poppins'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _currentQuestion.prompt,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.bold,
                fontSize: 20,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentQuestion.subPrompt,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRapidOptionsGrid() {
    const letters = ['A', 'B', 'C', 'D'];
    return Column(
      children: List.generate(_currentQuestion.options.length, (idx) {
        final opt = _currentQuestion.options[idx];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BouncingTapWidget(
            onTap: () => _handleOptionSelected(opt),
            scaleFactor: 0.98,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3), width: 1.2),
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      letters[idx],
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      opt,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Icon(Icons.touch_app_outlined, size: 18, color: Colors.grey),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDirectInputView() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Direct Clinical Entry',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _directInputCtrl,
              autofocus: true,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'e.g. +2.50 / -1.00 x 90 or -3.25 D',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onSubmitted: (_) => _handleDirectSubmit(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _quickChip('Plano', () => _directInputCtrl.text = '0.00'),
                _quickChip('+0.25', () => _directInputCtrl.text += '+0.25'),
                _quickChip('-0.25', () => _directInputCtrl.text += '-0.25'),
                _quickChip('Axis 90°', () => _directInputCtrl.text += ' x 90'),
                _quickChip('Axis 180°', () => _directInputCtrl.text += ' x 180'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _handleDirectSubmit,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Submit Calculation', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildFeedbackCard(bool isDark) {
    final statusColor = _isAnswerCorrect ? AppColors.success : AppColors.error;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: statusColor, width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    _isAnswerCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: statusColor,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAnswerCorrect ? 'Correct! Excellent clinical analysis.' : 'Incorrect answer.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: statusColor,
                          ),
                        ),
                        Text(
                          'Correct Answer: ${_currentQuestion.correctAnswer}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (_selectedOption != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            'Your Answer: $_selectedOption',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: statusColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              // Professor's Socratic Step-by-Step Breakdown
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('👨‍🏫', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Professor\'s Step-by-Step Breakdown:',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentQuestion.stepByStepExplanation,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Clinical Pearl
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Clinical Pearl: ${_currentQuestion.clinicalPearl}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            onPressed: () {
              if (_secondsRemaining > 0) {
                _nextQuestion();
              } else {
                _showRoundSummaryDialog();
              }
            },
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _secondsRemaining > 0 ? 'Next Drill Question' : 'View Session Results',
              style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
