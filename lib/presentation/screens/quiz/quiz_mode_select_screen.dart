import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_parser.dart';
import '../../../domain/entities/prescription.dart';
import '../../../domain/entities/transposition_result.dart';
import '../../../services/prescription_generator.dart';
import '../../providers/student_provider.dart';
import '../../widgets/bouncing_tap_widget.dart';

class QuizModeSelectScreen extends StatelessWidget {
  const QuizModeSelectScreen({super.key});

  static const _modes = [
    {
      'mode': 'free',
      'title': 'Free Practice',
      'desc': 'Unlimited questions with Diopter step input',
      'emoji': '🎮',
      'color': AppColors.primary,
    },
    {
      'mode': 'mcq',
      'title': 'Multiple Choice',
      'desc': '4 options — spot the correct answer',
      'emoji': '🔘',
      'color': AppColors.accent,
    },
    {
      'mode': 'timed',
      'title': 'Timed Challenge',
      'desc': '60-second countdown with speed XP bonus',
      'emoji': '⏱️',
      'color': AppColors.streakFire,
    },
    {
      'mode': 'stepbystep',
      'title': 'Step-by-Step',
      'desc': 'Enter each step — full marks for process',
      'emoji': '🪜',
      'color': AppColors.success,
    },
    {
      'mode': 'identify_error',
      'title': 'Identify the Error',
      'desc': 'Find what went wrong in a calculation',
      'emoji': '🔍',
      'color': AppColors.warning,
    },
    {
      'mode': 'clinical',
      'title': 'Clinical Scenario',
      'desc': 'Real patient cases with context',
      'emoji': '🏥',
      'color': AppColors.error,
    },
    {
      'mode': 'srs',
      'title': 'SRS Review',
      'desc': 'Practice high-yield boundary prescriptions',
      'emoji': '🃏',
      'color': AppColors.levelBadge,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Modes', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.emoji_events_outlined, color: AppColors.accent),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Choose your challenge mode. OptiBot provides instant optical explanations and awards clinical XP!',
                    style: TextStyle(fontSize: 13, fontFamily: 'Poppins', color: AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
          // Featured: Professor's Speed Challenge & 5 Game Levels
          BouncingTapWidget(
            onTap: () => context.push('/quiz/speed-challenge'),
            scaleFactor: 0.98,
            child: Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E3C72).withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('⚡', style: TextStyle(fontSize: 28)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.xpGold,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'NEW · 5 LEVELS',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Professor\'s Speed Drill',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const Text(
                          '60s drill · Combos · Socratic Feedback',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
          ..._modes.map((m) => _buildModeCard(context, m)),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildModeCard(BuildContext context, Map<String, Object> mode) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: (mode['color'] as Color).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(mode['emoji'] as String, style: const TextStyle(fontSize: 24)),
          ),
        ),
        title: Text(
          mode['title'] as String,
          style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
        ),
        subtitle: Text(
          mode['desc'] as String,
          style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => QuizSessionScreen(mode: mode['mode'] as String, band: 1),
        )),
      ),
    );
  }
}

class QuizSessionScreen extends ConsumerStatefulWidget {
  final String mode;
  final int band;
  const QuizSessionScreen({super.key, required this.mode, required this.band});

  @override
  ConsumerState<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends ConsumerState<QuizSessionScreen> {
  late Prescription _prescription;
  late TranspositionResult _result;

  // MCQ options
  List<Prescription> _mcqOptions = [];
  Prescription? _selectedMcq;

  // Timed challenge
  Timer? _timer;
  int _secondsLeft = 60;

  // Free / Clinical inputs
  final _sphereCtrl = TextEditingController();
  final _cylCtrl = TextEditingController();
  final _axisCtrl = TextEditingController();

  // Step by step
  int _currentStepIndex = 1;
  final _step1Ctrl = TextEditingController();
  final _step2Ctrl = TextEditingController();
  final _step3Ctrl = TextEditingController();
  bool _step1Valid = false;
  bool _step2Valid = false;
  bool _step3Valid = false;

  // Identify Error
  Prescription? _wrongAttempt;
  String _errorReason = '';
  int _correctErrorOption = 0;
  int? _selectedErrorOption;

  // Clinical Scenario Vignette
  String _clinicalScenario = '';

  bool _submitted = false;
  bool _isCorrect = false;
  int _xpEarned = 0;

  @override
  void initState() {
    super.initState();
    _initQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sphereCtrl.dispose();
    _cylCtrl.dispose();
    _axisCtrl.dispose();
    _step1Ctrl.dispose();
    _step2Ctrl.dispose();
    _step3Ctrl.dispose();
    super.dispose();
  }

  void _initQuestion() {
    _prescription = PrescriptionGenerator.generate(band: widget.band);
    _result = TranspositionCalculator.simple(_prescription);
    _submitted = false;
    _isCorrect = false;
    _xpEarned = 0;

    _sphereCtrl.clear();
    _cylCtrl.clear();
    _axisCtrl.clear();
    _step1Ctrl.clear();
    _step2Ctrl.clear();
    _step3Ctrl.clear();
    _currentStepIndex = 1;
    _step1Valid = false;
    _step2Valid = false;
    _step3Valid = false;
    _selectedMcq = null;
    _selectedErrorOption = null;

    final correct = _result.transposed!;

    if (widget.mode == 'mcq') {
      final distractors = PrescriptionGenerator.generateDistractors(correct);
      _mcqOptions = [correct, ...distractors.take(3)]..shuffle();
    } else if (widget.mode == 'timed') {
      _secondsLeft = 60;
      final distractors = PrescriptionGenerator.generateDistractors(correct);
      _mcqOptions = [correct, ...distractors.take(3)]..shuffle();
      _startTimer();
    } else if (widget.mode == 'identify_error') {
      _setupIdentifyError();
    } else if (widget.mode == 'clinical') {
      _setupClinicalScenario();
      final distractors = PrescriptionGenerator.generateDistractors(correct);
      _mcqOptions = [correct, ...distractors.take(3)]..shuffle();
    } else if (widget.mode == 'srs') {
      final distractors = PrescriptionGenerator.generateDistractors(correct);
      _mcqOptions = [correct, ...distractors.take(3)]..shuffle();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          if (!_submitted) {
            _submitTimedTimeout();
          }
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _submitTimedTimeout() {
    setState(() {
      _submitted = true;
      _isCorrect = false;
      _xpEarned = 5; // participation XP
    });
    ref.read(studentProvider.notifier).recordAttempt(
      isCorrect: false,
      xpReward: 5,
      topic: 'simple',
      mode: 'timed',
    );
  }

  void _setupIdentifyError() {
    final orig = _prescription;
    final seed = DateTime.now().millisecond % 3;
    if (seed == 0) {
      // Forgot to flip cylinder sign
      _wrongAttempt = Prescription(
        sphere: orig.sphere + orig.cylinder,
        cylinder: orig.cylinder,
        axis: orig.axis <= 90 ? orig.axis + 90 : orig.axis - 90,
      );
      _correctErrorOption = 0;
      _errorReason = 'The cylinder sign was not reversed (should be opposite sign).';
    } else if (seed == 1) {
      // Wrong sphere (did not add cylinder)
      _wrongAttempt = Prescription(
        sphere: orig.sphere,
        cylinder: -orig.cylinder,
        axis: orig.axis <= 90 ? orig.axis + 90 : orig.axis - 90,
      );
      _correctErrorOption = 1;
      _errorReason = 'The sphere was unchanged (original cylinder was not added algebraically).';
    } else {
      // Wrong axis rotation
      _wrongAttempt = Prescription(
        sphere: orig.sphere + orig.cylinder,
        cylinder: -orig.cylinder,
        axis: orig.axis, // unchanged
      );
      _correctErrorOption = 2;
      _errorReason = 'The axis was not rotated by 90°.';
    }
  }

  void _setupClinicalScenario() {
    final scenarios = [
      'An ophthalmologist writes a plus-cylinder prescription for a 34-year-old patient. The optical finishing lab surfaces toric lenses in minus-cylinder form. Convert the prescription for laboratory edging.',
      'A patient is receiving diagnostic toric contact lenses. Your trial set is calibrated in minus-cylinder notation. Transpose this prescription to determine the correct contact lens trial.',
      'Quality assurance verification: An automated lensmeter reading reads in minus-cylinder form, but the clinic chart specifies plus-cylinder. Verify equivalence by transposing.',
    ];
    _clinicalScenario = scenarios[DateTime.now().millisecond % scenarios.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeTitle, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        actions: [
          if (widget.mode == 'timed')
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (_secondsLeft <= 10 ? AppColors.error : AppColors.streakFire).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _secondsLeft <= 10 ? AppColors.error : AppColors.streakFire,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer,
                        size: 16,
                        color: _secondsLeft <= 10 ? AppColors.error : AppColors.streakFire,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$_secondsLeft s',
                        style: TextStyle(
                          color: _secondsLeft <= 10 ? AppColors.error : AppColors.streakFire,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (widget.mode == 'clinical') _buildClinicalVignette(),
            if (widget.mode == 'identify_error') _buildIdentifyErrorCard() else _buildQuestionCard(),
            const SizedBox(height: 20),
            if (!_submitted) _buildModeSpecificInput(),
            if (_submitted) _buildFeedback(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  String get _modeTitle {
    switch (widget.mode) {
      case 'mcq':
        return 'Multiple Choice';
      case 'timed':
        return 'Timed Challenge';
      case 'stepbystep':
        return 'Step-by-Step';
      case 'identify_error':
        return 'Spot the Error';
      case 'clinical':
        return 'Clinical Case';
      case 'srs':
        return 'SRS Mastery';
      default:
        return 'Free Practice';
    }
  }

  Widget _buildClinicalVignette() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🏥', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Patient Scenario:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins', fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  _clinicalScenario,
                  style: const TextStyle(fontSize: 13, fontFamily: 'Poppins', height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Card(
      color: AppColors.primary.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Text('Transpose this prescription:',
                style: TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Poppins')),
            const SizedBox(height: 10),
            Text(
              _prescription.formatted,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _prescription.isPlusCylinder ? 'Convert to minus cylinder form' : 'Convert to plus cylinder form',
              style: const TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Poppins'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentifyErrorCard() {
    return Card(
      color: AppColors.warning.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.warning, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.search_rounded, color: AppColors.warning),
                SizedBox(width: 8),
                Text(
                  'Spot the Calculation Error:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Poppins'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Original Rx: ${_prescription.formatted}',
                      style: const TextStyle(fontSize: 14, fontFamily: 'Poppins')),
                  const SizedBox(height: 4),
                  Text(
                    'Apprentice Attempt: ${_wrongAttempt?.formatted ?? ''}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.error,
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

  Widget _buildModeSpecificInput() {
    if (widget.mode == 'mcq' || widget.mode == 'timed' || widget.mode == 'clinical' || widget.mode == 'srs') {
      return _buildMcqOptions();
    } else if (widget.mode == 'identify_error') {
      return _buildIdentifyErrorOptions();
    } else if (widget.mode == 'stepbystep') {
      return _buildStepByStepInputs();
    } else {
      return Column(
        children: [
          _buildAnswerInputs(),
          _buildSubmitBtn(),
        ],
      );
    }
  }

  Widget _buildMcqOptions() {
    const letters = ['A', 'B', 'C', 'D'];
    return Column(
      children: [
        ..._mcqOptions.asMap().entries.map((entry) {
          final idx = entry.key;
          final opt = entry.value;
          final isSelected = _selectedMcq == opt;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BouncingTapWidget(
              onTap: () {
                setState(() => _selectedMcq = opt);
                _submitMcq(opt);
              },
              scaleFactor: 0.98,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : null,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isSelected
                          ? AppColors.primary
                          : (Theme.of(context).brightness == Brightness.dark
                              ? Colors.white12
                              : Colors.grey.withValues(alpha: 0.2)),
                      child: Text(
                        letters[idx],
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        opt.formatted,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _submitMcq(Prescription chosen) {
    _timer?.cancel();
    final correct = _result.transposed!;
    final isCorrect = chosen.formatted == correct.formatted;

    int xp = isCorrect ? 25 : 5;
    if (widget.mode == 'timed' && isCorrect) {
      xp += 10; // Speed bonus
    } else if (widget.mode == 'clinical' && isCorrect) {
      xp += 5; // Clinical scenario bonus
    }

    setState(() {
      _submitted = true;
      _isCorrect = isCorrect;
      _xpEarned = xp;
    });

    ref.read(studentProvider.notifier).recordAttempt(
      isCorrect: isCorrect,
      xpReward: xp,
      topic: 'simple',
      mode: widget.mode,
    );
  }

  Widget _buildIdentifyErrorOptions() {
    final options = [
      'Cylinder sign was not flipped (kept same sign)',
      'Sphere calculation error (algebraic sum incorrect)',
      'Axis was not rotated by 90°',
      'No error made — this transposition is correct',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Which diagnosis is correct?',
            style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        ...options.asMap().entries.map((entry) {
          final idx = entry.key;
          final text = entry.value;
          final isSelected = _selectedErrorOption == idx;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BouncingTapWidget(
              onTap: () => _submitIdentifyError(idx),
              scaleFactor: 0.98,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: isSelected ? AppColors.warning.withValues(alpha: 0.12) : null,
                  border: Border.all(
                    color: isSelected ? AppColors.warning : Colors.grey.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _submitIdentifyError(int chosen) {
    final isCorrect = chosen == _correctErrorOption;
    const xp = 30;

    setState(() {
      _submitted = true;
      _isCorrect = isCorrect;
      _selectedErrorOption = chosen;
      _xpEarned = isCorrect ? xp : 5;
    });

    ref.read(studentProvider.notifier).recordAttempt(
      isCorrect: isCorrect,
      xpReward: _xpEarned,
      topic: 'simple',
      mode: 'identify_error',
    );
  }

  Widget _buildStepByStepInputs() {
    final correct = _result.transposed!;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Step-by-Step Guided Solution',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Poppins')),
            const SizedBox(height: 16),

            // Step 1: Sphere
            _buildStepRow(
              stepNumber: 1,
              title: 'New Sphere = F1 + F2',
              hint: 'Algebraic sum (e.g. +2.50)',
              controller: _step1Ctrl,
              isValid: _step1Valid,
              isActive: _currentStepIndex == 1,
              onCheck: () {
                final val = OptiNumberParser.tryParseDouble(_step1Ctrl.text);
                if (val != null && (val - correct.sphere).abs() < 0.13) {
                  setState(() {
                    _step1Valid = true;
                    _currentStepIndex = 2;
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Step 1 incorrect: Sphere = Original Sphere + Cylinder')),
                  );
                }
              },
            ),
            const Divider(height: 28),

            // Step 2: Cylinder
            _buildStepRow(
              stepNumber: 2,
              title: 'New Cylinder = Reverse Sign',
              hint: 'Opposite sign, same power (e.g. -1.50)',
              controller: _step2Ctrl,
              isValid: _step2Valid,
              isActive: _currentStepIndex == 2,
              onCheck: () {
                final val = OptiNumberParser.tryParseDouble(_step2Ctrl.text);
                if (val != null && (val - correct.cylinder).abs() < 0.13) {
                  setState(() {
                    _step2Valid = true;
                    _currentStepIndex = 3;
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Step 2 incorrect: Keep the same cylinder power and invert sign')),
                  );
                }
              },
            ),
            const Divider(height: 28),

            // Step 3: Axis
            _buildStepRow(
              stepNumber: 3,
              title: 'New Axis = Rotate 90°',
              hint: 'Axis between 1° and 180°',
              controller: _step3Ctrl,
              isValid: _step3Valid,
              isActive: _currentStepIndex == 3,
              onCheck: () {
                final val = OptiNumberParser.tryParseInt(_step3Ctrl.text);
                final isAxisCorrect = OptiNumberParser.isAxisMatch(
                  val,
                  correct.axis,
                  cylPower: correct.cylinder,
                  toleranceDeg: 1,
                );

                if (isAxisCorrect) {
                  setState(() {
                    _step3Valid = true;
                    _submitted = true;
                    _isCorrect = true;
                    _xpEarned = 30;
                  });
                  ref.read(studentProvider.notifier).recordAttempt(
                    isCorrect: true,
                    xpReward: 30,
                    topic: 'simple',
                    mode: 'stepbystep',
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Step 3 incorrect: Rotate by 90° (axis ± 90°)')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow({
    required int stepNumber,
    required String title,
    required String hint,
    required TextEditingController controller,
    required bool isValid,
    required bool isActive,
    required VoidCallback onCheck,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: isValid
                  ? AppColors.success
                  : (isActive ? AppColors.primary : Colors.grey.withValues(alpha: 0.3)),
              child: Text(
                isValid ? '✓' : '$stepNumber',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: isActive && !isValid,
                keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                decoration: InputDecoration(
                  hintText: hint,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (!isValid)
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: isActive ? onCheck : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(70, 44),
                  ),
                  child: const Text('Check'),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnswerInputs() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Transposed Answer:', style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
            const SizedBox(height: 14),
            TextField(
              controller: _sphereCtrl,
              keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
              decoration: InputDecoration(
                labelText: 'New Sphere (e.g. +3.50)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.exposure_outlined, size: 18),
                  tooltip: 'Toggle Sign',
                  onPressed: () {
                    final t = _sphereCtrl.text.trim();
                    if (t.startsWith('+')) {
                      _sphereCtrl.text = '-${t.substring(1)}';
                    } else if (t.startsWith('-')) {
                      _sphereCtrl.text = '+${t.substring(1)}';
                    } else if (t.isNotEmpty) {
                      _sphereCtrl.text = '-$t';
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cylCtrl,
              keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
              decoration: InputDecoration(
                labelText: 'New Cylinder (e.g. -2.00)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.exposure_outlined, size: 18),
                  tooltip: 'Toggle Sign',
                  onPressed: () {
                    final t = _cylCtrl.text.trim();
                    if (t.startsWith('+')) {
                      _cylCtrl.text = '-${t.substring(1)}';
                    } else if (t.startsWith('-')) {
                      _cylCtrl.text = '+${t.substring(1)}';
                    } else if (t.isNotEmpty) {
                      _cylCtrl.text = '-$t';
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _axisCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'New Axis (1°–180°)'),
            ),
            const SizedBox(height: 12),
            // Quick preset chips for rapid entry
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _quickChip('Plano', () => _sphereCtrl.text = '0.00'),
                _quickChip('+0.25', () => _appendSphere(0.25)),
                _quickChip('−0.25', () => _appendSphere(-0.25)),
                _quickChip('Axis 90°', () => _axisCtrl.text = '90'),
                _quickChip('Axis 180°', () => _axisCtrl.text = '180'),
              ],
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
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      visualDensity: VisualDensity.compact,
    );
  }

  void _appendSphere(double delta) {
    final cur = OptiNumberParser.parseDoubleOrDefault(_sphereCtrl.text, 0.0);
    final next = cur + delta;
    _sphereCtrl.text = next >= 0 ? '+${next.toStringAsFixed(2)}' : next.toStringAsFixed(2);
  }

  Widget _buildSubmitBtn() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ElevatedButton.icon(
        onPressed: _submitFree,
        icon: const Icon(Icons.check_circle_outline),
        label: const Text('Submit Answer'),
      ),
    );
  }

  void _submitFree() {
    final correct = _result.transposed!;
    final sph = OptiNumberParser.tryParseDouble(_sphereCtrl.text);
    final cyl = OptiNumberParser.tryParseDouble(_cylCtrl.text);
    final axis = OptiNumberParser.tryParseInt(_axisCtrl.text);

    final isSphMatch = sph != null && (sph - correct.sphere).abs() < 0.13;
    final isCylMatch = cyl != null && (cyl - correct.cylinder).abs() < 0.13;
    final isAxisMatch = OptiNumberParser.isAxisMatch(
      axis,
      correct.axis,
      cylPower: correct.cylinder,
      toleranceDeg: 1,
    );

    final isCorrect = isSphMatch && isCylMatch && isAxisMatch;

    final xp = isCorrect ? 25 : 5;
    setState(() {
      _submitted = true;
      _isCorrect = isCorrect;
      _xpEarned = xp;
    });

    ref.read(studentProvider.notifier).recordAttempt(
      isCorrect: isCorrect,
      xpReward: xp,
      topic: 'simple',
      mode: 'free',
    );
  }

  Widget _buildFeedback() {
    return Column(
      children: [
        Card(
          color: _isCorrect ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: _isCorrect ? AppColors.success : AppColors.error, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(
                  _isCorrect ? Icons.check_circle : Icons.cancel,
                  size: 46,
                  color: _isCorrect ? AppColors.success : AppColors.error,
                ),
                const SizedBox(height: 10),
                Text(
                  _isCorrect ? '✅ Correct! +$_xpEarned XP' : '❌ Not quite... +$_xpEarned XP',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _isCorrect ? AppColors.success : AppColors.error,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 12),
                if (widget.mode == 'identify_error') ...[
                  Text(
                    'Error Diagnostic:\n$_errorReason',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontFamily: 'Poppins'),
                  ),
                ] else ...[
                  Text(
                    'Correct Answer:\n${_result.transposed!.formatted}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // OptiBot explanation
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.smart_toy_outlined, color: AppColors.primary, size: 22),
                    SizedBox(width: 8),
                    Text('OptiBot Clinical Breakdown:',
                        style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                  ],
                ),
                const SizedBox(height: 12),
                ..._result.steps.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${e.key + 1}. ${e.value.title}: ${e.value.calculation} = ${e.value.result}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  ),
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _initQuestion();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Next Question'),
            ),
            const SizedBox(width: 14),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Exit Hub'),
            ),
          ],
        ),
      ],
    );
  }
}

class QuizResultScreen extends StatelessWidget {
  final int correct;
  final int total;
  final int xpEarned;
  const QuizResultScreen({super.key, required this.correct, required this.total, required this.xpEarned});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (correct / total * 100).round();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Complete!', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 80, color: AppColors.xpGold),
              const SizedBox(height: 20),
              Text(
                '$correct / $total correct ($pct%)',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
              ),
              const SizedBox(height: 10),
              Text(
                '+$xpEarned XP earned!',
                style: const TextStyle(fontSize: 18, color: AppColors.primary, fontFamily: 'Poppins'),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Quiz Hub'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
