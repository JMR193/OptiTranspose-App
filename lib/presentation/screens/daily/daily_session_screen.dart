import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/prescription.dart';
import '../../../services/prescription_generator.dart';
import '../../../domain/entities/transposition_result.dart';
import '../../providers/student_provider.dart';

class DailySessionScreen extends ConsumerStatefulWidget {
  const DailySessionScreen({super.key});
  @override
  ConsumerState<DailySessionScreen> createState() => _DailySessionScreenState();
}

class _DailySessionScreenState extends ConsumerState<DailySessionScreen> {
  int _current = 0;
  int _correct = 0;
  final int _total = 6;
  late List<_DailyQ> _questions;
  bool _answered = false;
  bool _lastAnswerCorrect = false;
  Prescription? _selectedOption;
  bool _sessionDone = false;

  @override
  void initState() {
    super.initState();
    _questions = List.generate(_total, (i) {
      final rx = PrescriptionGenerator.generate(band: 1);
      final result = TranspositionCalculator.simple(rx);
      return _DailyQ(rx: rx, result: result);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sessionDone) return _buildCompletionScreen();

    final q = _questions[_current];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Challenge", style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: _current / _total,
            backgroundColor: Colors.white30,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${_current + 1} of $_total',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Row(
                  children: List.generate(
                    _total,
                    (i) => Container(
                      margin: const EdgeInsets.only(left: 5),
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _current
                            ? AppColors.success
                            : (i == _current
                                ? AppColors.primary
                                : Theme.of(context).colorScheme.outlineVariant),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Question
            Card(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      'Transpose to opposite cylinder sign:',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      q.rx.formatted,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // MCQ Options
            if (!_answered)
              ...q.options.map((opt) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => _checkAnswer(opt, q),
                      child: Text(
                        opt.formatted,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  )),
            if (_answered) ...[
              Card(
                color: _lastAnswerCorrect
                    ? AppColors.success.withValues(alpha: 0.12)
                    : AppColors.error.withValues(alpha: 0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: _lastAnswerCorrect ? AppColors.success : AppColors.error,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Icon(
                        _lastAnswerCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: _lastAnswerCorrect ? AppColors.success : AppColors.error,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _lastAnswerCorrect
                            ? '✅ Excellent! That is correct!'
                            : '❌ Not Quite. Let\'s review!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _lastAnswerCorrect ? AppColors.success : AppColors.error,
                        ),
                      ),
                      if (!_lastAnswerCorrect && _selectedOption != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'You selected: ${_selectedOption!.formatted}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Correct Transposition: ${q.result.transposed!.formatted}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        q.result.steps.map((s) => '• ${s.title}: ${s.result}').join('\n'),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _next,
                icon: const Icon(Icons.navigate_next_rounded),
                label: Text(_current + 1 < _total ? 'Next Question' : 'Finish Session'),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _checkAnswer(Prescription opt, _DailyQ q) {
    if (_answered) return;
    final isCorrect = opt.formatted == q.result.transposed!.formatted;
    setState(() {
      _answered = true;
      _lastAnswerCorrect = isCorrect;
      _selectedOption = opt;
      if (isCorrect) _correct++;
    });

    ref.read(studentProvider.notifier).recordAttempt(
      isCorrect: isCorrect,
      xpReward: isCorrect ? 15 : 5,
      topic: 'daily',
      mode: 'daily_challenge',
    );
  }

  void _next() {
    if (_current + 1 >= _total) {
      setState(() => _sessionDone = true);
    } else {
      setState(() {
        _current++;
        _answered = false;
      });
    }
  }

  Widget _buildCompletionScreen() {
    final pct = (_correct / _total * 100).round();
    final xpGained = (_correct * 15) + ((_total - _correct) * 5);
    final student = ref.watch(studentProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 72)),
                const SizedBox(height: 16),
                const Text(
                  "Today's Challenge Complete!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$_correct / $_total correct ($pct%)',
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.primary,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '+$xpGained XP earned!',
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.xpGold,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.streakFire.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.streakFire.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        '${student.streak} Day Streak · Lv. ${student.level} ${student.levelTitle}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Return to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyQ {
  final Prescription rx;
  final TranspositionResult result;
  late final List<Prescription> options;

  _DailyQ({required this.rx, required this.result}) {
    final correct = result.transposed!;
    final distractors = PrescriptionGenerator.generateDistractors(correct);
    options = [correct, ...distractors.take(3)]..shuffle();
  }
}
