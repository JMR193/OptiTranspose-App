import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/entities/prescription.dart';
import '../../domain/entities/transposition_result.dart';
import '../../domain/entities/astigmatism_analysis.dart';
import '../../domain/entities/keratometry_result.dart';

/// Intent categories recognized by OptiBot's neuro-symbolic engine
enum OptiBotIntent {
  greeting,
  prescriptionAnalysis,
  keratometryAnalysis,
  askExplain,
  askExample,
  askWhyRule,
  requestTest,
  requestHint,
  startSocraticCase,
  answerSocraticCase,
  reportConfused,
  reportMistake,
  askClinical,
  askFormula,
  smallTalk,
  unknown,
}

/// Conversation state in the FSM
enum OptiBotState {
  idle,
  greeting,
  explaining,
  givingExample,
  testing,
  awaitingAnswer,
  givingHint,
  hinting2,
  hinting3,
  evaluatingAnswer,
  praising,
  correcting,
  encouragingAfterFail,
  socraticTreeActive,
  clinicalStory,
  reviewingError,
}

/// Interactive choice chip or deep-link action button attached to a message
class OptiBotChoiceOption {
  final String label;
  final String payload;
  final String? iconEmoji;
  final String? routeToOpen; // e.g. '/calculator', '/tools/keratometry'

  const OptiBotChoiceOption({
    required this.label,
    required this.payload,
    this.iconEmoji,
    this.routeToOpen,
  });
}

enum OptiBotAction { showOpticalCross, openLesson, openQuiz, openDailyTask }

/// A single OptiBot message with rich interactive capabilities
class OptiBotMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;
  final OptiBotAction? action;
  final List<OptiBotChoiceOption>? options;
  final Prescription? parsedRx;

  const OptiBotMessage({
    required this.text,
    required this.isBot,
    required this.timestamp,
    this.action,
    this.options,
    this.parsedRx,
  });
}

/// The complete Neuro-Symbolic AI Optometry Teacher Engine.
/// Runs 100% offline in pure Dart — zero latency, zero remote APIs, zero tracking.
class OptiBotEngine {
  static final OptiBotEngine instance = OptiBotEngine._();
  OptiBotEngine._();

  // ── State ─────────────────────────────────────────────────────────────────
  OptiBotState _state = OptiBotState.idle;
  final List<OptiBotMessage> _history = [];
  String _studentName = 'Colleague';
  int _difficultyBand = 1;
  String _personality = 'friendly'; // friendly | formal | strict
  Map<String, int> _errorCounts = {};

  // ── Knowledge base (loaded from JSON assets) ──────────────────────────────
  Map<String, dynamic> _conceptsQA = {};
  Map<String, dynamic> _workedExamples = {};
  Map<String, dynamic> _commonMistakes = {};
  Map<String, dynamic> _clinicalContext = {};
  Map<String, dynamic> _dialogueTrees = {};
  List<String> _dailyTips = [];

  bool _loaded = false;

  // Pending test question
  String? _pendingQuestion;
  String? _pendingAnswer;
  String? _pendingExplanation;
  List<OptiBotChoiceOption>? _pendingOptions;
  int _hintLevel = 0;

  // Active Socratic Tree State
  Map<String, dynamic>? _activeTree;
  int _treeStep = 0; // 0 = initial, 1 = follow-up

  /// Initialize engine and load knowledge base from assets
  Future<void> initialize({
    required String studentName,
    required int difficultyBand,
    required String personality,
    Map<String, int>? errorCounts,
  }) async {
    _studentName = studentName.isNotEmpty ? studentName : 'Colleague';
    _difficultyBand = difficultyBand;
    _personality = personality;
    _errorCounts = errorCounts ?? {};

    if (!_loaded) {
      await _loadKnowledge();
      _loaded = true;
    }
  }

  Future<void> _loadKnowledge() async {
    try {
      final conceptsRaw = await rootBundle.loadString('assets/knowledge/concepts_qa.json');
      _conceptsQA = json.decode(conceptsRaw) as Map<String, dynamic>;

      final examplesRaw = await rootBundle.loadString('assets/knowledge/worked_examples.json');
      _workedExamples = json.decode(examplesRaw) as Map<String, dynamic>;

      final mistakesRaw = await rootBundle.loadString('assets/knowledge/common_mistakes.json');
      _commonMistakes = json.decode(mistakesRaw) as Map<String, dynamic>;

      final clinicalRaw = await rootBundle.loadString('assets/knowledge/clinical_context.json');
      _clinicalContext = json.decode(clinicalRaw) as Map<String, dynamic>;

      final tipsRaw = await rootBundle.loadString('assets/knowledge/daily_tips.json');
      final tipsData = json.decode(tipsRaw) as Map<String, dynamic>;
      _dailyTips = List<String>.from(tipsData['tips'] as List);

      final treesRaw = await rootBundle.loadString('assets/knowledge/dialogue_trees.json');
      _dialogueTrees = json.decode(treesRaw) as Map<String, dynamic>;
    } catch (e) {
      _loadFallbackKnowledge();
    }
  }

  void _loadFallbackKnowledge() {
    _conceptsQA = _builtInConcepts;
    _dailyTips = _builtInTips;
  }

  // ── Public API ────────────────────────────────────────────────────────────

  int get difficultyBand => _difficultyBand;
  String get personality => _personality;
  Map<String, dynamic> get commonMistakes => _commonMistakes;
  Map<String, dynamic> get dialogueTrees => _dialogueTrees;

  void updateStudentContext({
    String? name,
    int? band,
    String? personality,
    Map<String, int>? errorCounts,
  }) {
    if (name != null && name.isNotEmpty) _studentName = name;
    if (band != null) _difficultyBand = band;
    if (personality != null) _personality = personality;
    if (errorCounts != null) _errorCounts = errorCounts;
  }

  /// Process a user message and return OptiBot's response(s)
  Future<List<OptiBotMessage>> respond(String userInput) async {
    final trimmedInput = userInput.trim();
    final lowerInput = trimmedInput.toLowerCase();

    // 1. Check if input is a Socratic Case selection
    if (_state == OptiBotState.socraticTreeActive && _activeTree != null) {
      final socraticResp = _handleSocraticResponse(trimmedInput);
      if (socraticResp != null) {
        _history.addAll(socraticResp);
        return socraticResp;
      }
    }

    // 2. Dual-Eye Prescription Matcher (OD & OS together)
    final detectedDualRx = _tryParseDualEye(trimmedInput);
    if (detectedDualRx != null) {
      final dualResp = _generateDualEyeResponse(detectedDualRx.$1, detectedDualRx.$2);
      _history.add(dualResp);
      return [dualResp];
    }

    // 3. Symbolic Prescription Matcher (Single Eye)
    final detectedRx = _tryParsePrescription(trimmedInput);
    if (detectedRx != null) {
      final rxResp = _generateRxAnalysisResponse(detectedRx, userPrompt: trimmedInput);
      _history.add(rxResp);
      return [rxResp];
    }

    // 4. Symbolic Keratometry Matcher
    final detectedK = _tryParseKeratometry(trimmedInput);
    if (detectedK != null) {
      final kResp = _generateKeratometryResponse(detectedK);
      _history.add(kResp);
      return [kResp];
    }

    // 4. Intent Classification
    final intent = _classify(lowerInput);
    final responses = <OptiBotMessage>[];

    switch (intent) {
      case OptiBotIntent.greeting:
        responses.add(_msg(
          _greetingResponse(),
          options: const [
            OptiBotChoiceOption(label: '🔬 Transposition Rules', payload: 'explain transposition', iconEmoji: '🔬'),
            OptiBotChoiceOption(label: '🎯 Socratic Case Mystery', payload: 'start clinical mystery', iconEmoji: '🎯'),
            OptiBotChoiceOption(label: '👁️ K Readings & Astigmatism', payload: 'explain keratometry', iconEmoji: '👁️'),
            OptiBotChoiceOption(label: '⚡ Test My Knowledge', payload: 'test me', iconEmoji: '⚡'),
          ],
        ));
        _state = OptiBotState.greeting;
        break;

      case OptiBotIntent.startSocraticCase:
        final socraticStart = _startRandomSocraticCase();
        responses.add(socraticStart);
        break;

      case OptiBotIntent.askExplain:
        final topic = _extractTopic(lowerInput);
        final explanation = _lookupExplanation(topic);
        _state = OptiBotState.explaining;
        responses.add(_msg(
          explanation,
          options: [
            const OptiBotChoiceOption(label: '✏️ Show Worked Example', payload: 'show example', iconEmoji: '✏️'),
            const OptiBotChoiceOption(label: '🧪 Test Me on This', payload: 'test me', iconEmoji: '🧪'),
            const OptiBotChoiceOption(label: '📐 Open Calculator', payload: 'open calculator', iconEmoji: '📐', routeToOpen: '/calculator'),
          ],
        ));
        break;

      case OptiBotIntent.askExample:
        final topic = _extractTopic(lowerInput);
        final example = _lookupExample(topic);
        responses.add(_msg(
          example,
          options: const [
            OptiBotChoiceOption(label: '🧪 Test Me Now', payload: 'test me', iconEmoji: '🧪'),
            OptiBotChoiceOption(label: '❓ Why does this rule work?', payload: 'why do we flip sign and rotate 90', iconEmoji: '❓'),
          ],
        ));
        _state = OptiBotState.givingExample;
        break;

      case OptiBotIntent.askWhyRule:
        final why = _lookupWhy(lowerInput);
        responses.add(_msg(
          why,
          options: const [
            OptiBotChoiceOption(label: '⚡ Drill me with a question', payload: 'test me', iconEmoji: '⚡'),
            OptiBotChoiceOption(label: '🏥 Clinical case story', payload: 'start clinical mystery', iconEmoji: '🏥'),
          ],
        ));
        break;

      case OptiBotIntent.requestTest:
        final q = _generateTestQuestion();
        _pendingQuestion = q['question'];
        _pendingAnswer = q['answer'];
        _pendingExplanation = q['explanation'];
        _pendingOptions = q['options'] as List<OptiBotChoiceOption>?;
        _hintLevel = 0;
        _state = OptiBotState.awaitingAnswer;

        responses.add(_msg(
          '🧪 **Clinical Test Question for $_studentName:**\n\n${q['question']}',
          options: _pendingOptions,
        ));
        break;

      case OptiBotIntent.requestHint:
        if (_state == OptiBotState.awaitingAnswer && _pendingQuestion != null) {
          _hintLevel++;
          final hint = _getHint(_hintLevel);
          _state = _hintLevel >= 3 ? OptiBotState.hinting3 : OptiBotState.hinting2;
          responses.add(_msg(hint, options: _pendingOptions));
        } else {
          responses.add(_msg(
            _tip('Hints are unlocked when actively solving a problem! Say "test me" to start a drill.'),
            options: const [OptiBotChoiceOption(label: 'Start Quiz Now', payload: 'test me', iconEmoji: '⚡')],
          ));
        }
        break;

      case OptiBotIntent.reportConfused:
        responses.add(_msg(_confusedResponse(lowerInput)));
        _state = OptiBotState.explaining;
        break;

      case OptiBotIntent.reportMistake:
        responses.add(_msg(_errorPatternAdvice()));
        break;

      case OptiBotIntent.askClinical:
        responses.add(_msg(_lookupClinical(lowerInput)));
        break;

      case OptiBotIntent.askFormula:
        responses.add(_msg(_lookupFormula(lowerInput)));
        break;

      case OptiBotIntent.smallTalk:
        responses.add(_msg(_smallTalkResponse(lowerInput)));
        break;

      case OptiBotIntent.prescriptionAnalysis:
      case OptiBotIntent.keratometryAnalysis:
      case OptiBotIntent.answerSocraticCase:
      case OptiBotIntent.unknown:
        if (_state == OptiBotState.awaitingAnswer && _pendingAnswer != null) {
          final evaluation = _evaluateAnswer(trimmedInput);
          responses.addAll(evaluation);
        } else {
          responses.add(_msg(
            _unknownResponse(trimmedInput),
            options: const [
              OptiBotChoiceOption(label: '📐 Transpose an Rx', payload: 'explain transposition', iconEmoji: '📐'),
              OptiBotChoiceOption(label: '🎯 Socratic Case', payload: 'start clinical mystery', iconEmoji: '🎯'),
              OptiBotChoiceOption(label: '👁️ K Readings Guide', payload: 'explain keratometry', iconEmoji: '👁️'),
              OptiBotChoiceOption(label: '⚡ Test My Knowledge', payload: 'test me', iconEmoji: '⚡'),
            ],
          ));
        }
        break;
    }

    _history.addAll(responses);
    return responses;
  }

  // ── Symbolic Rx and Keratometry Engines ────────────────────────────────────

  /// Tries to parse dual-eye input (OD and OS)
  (Prescription, Prescription)? _tryParseDualEye(String input) {
    final lower = input.toLowerCase();
    final hasOd = lower.contains('od') || lower.contains('re') || lower.contains('right');
    final hasOs = lower.contains('os') || lower.contains('le') || lower.contains('left');
    if (!hasOd || !hasOs) return null;

    final splitRegex = RegExp(r'(?:os|le|left(?:\s*eye)?)\s*[:=-]?', caseSensitive: false);
    final match = splitRegex.firstMatch(input);
    if (match == null) return null;

    final firstPart = input.substring(0, match.start);
    final secondPart = input.substring(match.end);

    final rx1 = _tryParsePrescription(firstPart);
    final rx2 = _tryParsePrescription(secondPart);

    if (rx1 != null && rx2 != null) {
      return (rx1, rx2);
    }
    return null;
  }

  /// Generates a complete binocular clinical consultation card
  OptiBotMessage _generateDualEyeResponse(Prescription od, Prescription os) {
    final odTrans = TranspositionCalculator.simple(od);
    final osTrans = TranspositionCalculator.simple(os);
    final odSe = TranspositionCalculator.sphericalEquivalent(od);
    final osSe = TranspositionCalculator.sphericalEquivalent(os);
    final odAstig = AstigmatismAnalysis.analyze(od);
    final osAstig = AstigmatismAnalysis.analyze(os);

    final sphDiff = (od.sphere - os.sphere).abs();
    final hasAniso = sphDiff >= 2.00;

    final sb = StringBuffer();
    sb.writeln('👁️ **Binocular Dual-Eye (OD & OS) Optical Consultation**\n');

    sb.writeln('🔵 **Right Eye (OD)**:');
    sb.writeln('• Original Rx: `${od.formatted}`');
    sb.writeln('• Transposed: `${odTrans.transposed?.formatted ?? od.formatted}`');
    sb.writeln('• Spherical Equivalent (SE): `${odSe.summary}`');
    sb.writeln('• Astigmatism: ${odAstig.type.title} (${odAstig.axisType.title})\n');

    sb.writeln('🟣 **Left Eye (OS)**:');
    sb.writeln('• Original Rx: `${os.formatted}`');
    sb.writeln('• Transposed: `${osTrans.transposed?.formatted ?? os.formatted}`');
    sb.writeln('• Spherical Equivalent (SE): `${osSe.summary}`');
    sb.writeln('• Astigmatism: ${osAstig.type.title} (${osAstig.axisType.title})\n');

    sb.writeln('⚖️ **Binocular Balance & Clinical Assessment**:');
    if (hasAniso) {
      sb.writeln('⚠️ **Significant Anisometropia Detected** (${sphDiff.toStringAsFixed(2)} D difference)!');
      sb.writeln('• High risk of **aniseikonia** (~1% retinal image size disparity per dioptre of anisometropia).');
      sb.writeln('• Downward gaze through multifocals may induce vertical prismatic imbalance (Prentice\'s rule). Consider slab-off bicentric grinding or contact lenses (Knapp\'s law).');
    } else {
      sb.writeln('✅ **Harmonious Spherical Balance**: Inter-eye sphere difference is ${sphDiff.toStringAsFixed(2)} D (within normal physiological tolerance ≤1.00 D).');
    }

    return OptiBotMessage(
      text: sb.toString(),
      isBot: true,
      timestamp: DateTime.now(),
      options: const [
        OptiBotChoiceOption(label: '📐 Open Both in Transposition Calculator', payload: 'open calculator', iconEmoji: '📐', routeToOpen: '/calculator'),
        OptiBotChoiceOption(label: '📖 Rx Guide & Glossary', payload: 'open optical glossary', iconEmoji: '📖', routeToOpen: '/tools/optical-glossary'),
        OptiBotChoiceOption(label: '🔺 Check Prentice Induced Prism', payload: 'open prentice', iconEmoji: '🔺', routeToOpen: '/tools/prentice'),
        OptiBotChoiceOption(label: '⚡ Test My Knowledge', payload: 'test me', iconEmoji: '⚡'),
      ],
    );
  }

  /// Tries to parse any spherocylinder or pure sphere input
  Prescription? _tryParsePrescription(String input) {
    var clean = input.replaceAll('deg', '').replaceAll('°', '').replaceAll('DS', '').replaceAll('DC', '').replaceAll('ds', '').replaceAll('dc', '').trim();
    if (clean.toLowerCase().contains('plano')) {
      clean = clean.toLowerCase().replaceAll('plano', '0.00');
    }

    // Pattern 1: Sphere / Cylinder x Axis (e.g. +2.00 / -1.50 x 90 or -3.00 -1.00 180)
    final spherocylRegex = RegExp(
      r'([+-]?\d+(?:\.\d+)?)\s*(?:/|,|\s)\s*([+-]?\d+(?:\.\d+)?)\s*(?:x|X|×|\*|@|\s)\s*(\d{1,3})',
    );
    final match = spherocylRegex.firstMatch(clean);
    if (match != null) {
      final s = double.tryParse(match.group(1)!);
      final c = double.tryParse(match.group(2)!);
      final a = int.tryParse(match.group(3)!);
      if (s != null && c != null && a != null && a >= 0 && a <= 180) {
        return Prescription(sphere: s, cylinder: c, axis: a == 0 ? 180 : a);
      }
    }

    // Pattern 2: Pure Sphere (e.g. +4.50 or -6.25 D)
    final pureSphereRegex = RegExp(r'^([+-]\d+(?:\.\d+)?)\s*(?:D|d)?$');
    final sphereMatch = pureSphereRegex.firstMatch(clean);
    if (sphereMatch != null) {
      final s = double.tryParse(sphereMatch.group(1)!);
      if (s != null && s.abs() <= 35.0) {
        return Prescription(sphere: s, cylinder: 0.0, axis: 180);
      }
    }

    return null;
  }

  /// Generates a complete clinical breakdown card for any detected prescription
  OptiBotMessage _generateRxAnalysisResponse(Prescription rx, {String? userPrompt}) {
    final trans = TranspositionCalculator.simple(rx);
    final se = TranspositionCalculator.sphericalEquivalent(rx);
    final astig = AstigmatismAnalysis.analyze(rx);
    final vertex = TranspositionCalculator.vertexDistance(rx, 12.0);

    final promptLower = userPrompt?.toLowerCase() ?? '';
    final isExplicitTransposition = promptLower.contains('transpose') || promptLower.contains('flip') || promptLower.contains('rule');

    final sb = StringBuffer();
    if (isExplicitTransposition && trans.steps.isNotEmpty) {
      sb.writeln('📐 **Step-by-Step Transposition Proof for `${rx.formatted}`:**\n');
      for (int i = 0; i < trans.steps.length; i++) {
        final step = trans.steps[i];
        sb.writeln('${i + 1}️⃣ **${step.title}**: ${step.rule}');
        sb.writeln('   • **Calculation**: ${step.calculation} = **${step.result}**');
        if (step.hint != null) sb.writeln('   • *Clinical Note*: ${step.hint}');
        sb.writeln();
      }
      sb.writeln('🎯 **Final Transposed Rx**: `${trans.transposed?.formatted ?? rx.formatted}`');
      sb.writeln('• **Spherical Equivalent (SE)**: `${se.summary}`');
      sb.writeln('• **Astigmatism Form**: ${astig.type.title} (${astig.axisType.title})\n');
    } else {
      sb.writeln('🔎 **Real-Time Prescription Optical Analysis**\n');
      sb.writeln('• **Input Rx**: `${rx.formatted}`');
      sb.writeln('• **Transposed Rx**: `${trans.transposed?.formatted ?? rx.formatted}`');
      sb.writeln('• **Spherical Equivalent (SE)**: `${se.summary}` (Places CLC on retina)');
      sb.writeln('• **Astigmatism Form**: ${astig.type.title}');
      sb.writeln('• **Axis Classification**: ${astig.axisType.title}');
      sb.writeln('• **Interval of Sturm**: ${astig.intervalOfSturmDiopters.toStringAsFixed(2)} D');
      sb.writeln('• **Vertex Shift (12mm BVD → Cornea)**: `${vertex.summary}`\n');
    }

    sb.writeln('Choose an action to explore this lens:');

    return OptiBotMessage(
      text: sb.toString(),
      isBot: true,
      timestamp: DateTime.now(),
      parsedRx: rx,
      options: const [
        OptiBotChoiceOption(label: '📐 Open in Transposition Calculator', payload: 'open calculator', iconEmoji: '📐', routeToOpen: '/calculator'),
        OptiBotChoiceOption(label: '🔬 Audit ANSI Z80.1 Tolerance', payload: 'open ansi checker', iconEmoji: '🔬', routeToOpen: '/tools/ansi'),
        OptiBotChoiceOption(label: '🔺 Calculate Induced Prism (Prentice)', payload: 'open prentice', iconEmoji: '🔺', routeToOpen: '/tools/prentice'),
        OptiBotChoiceOption(label: '👁️ Inspect in Optical Cross', payload: 'open optical cross', iconEmoji: '👁️', routeToOpen: '/calculator'),
      ],
    );
  }

  /// Tries to parse Keratometry readings (e.g. "43.00 @ 180 / 44.50 @ 90")
  SingleEyeKeratometry? _tryParseKeratometry(String input) {
    final kRegex = RegExp(
      r'(?:K1[:\s]*)?(\d{2}(?:\.\d+)?)\s*(?:@|x|X|at|\s)\s*(\d{1,3})\s*(?:/|,|and|\s)\s*(?:K2[:\s]*)?(\d{2}(?:\.\d+)?)\s*(?:@|x|X|at|\s)\s*(\d{1,3})',
    );
    final match = kRegex.firstMatch(input);
    if (match != null) {
      final k1 = double.tryParse(match.group(1)!);
      final a1 = int.tryParse(match.group(2)!);
      final k2 = double.tryParse(match.group(3)!);
      final a2 = int.tryParse(match.group(4)!);
      if (k1 != null && a1 != null && k2 != null && a2 != null && k1 >= 30 && k1 <= 65 && k2 >= 30 && k2 <= 65) {
        return SingleEyeKeratometry.calculate(k1D: k1, k1Axis: a1, k2D: k2, k2Axis: a2);
      }
    }
    return null;
  }

  OptiBotMessage _generateKeratometryResponse(SingleEyeKeratometry k) {
    final sb = StringBuffer();
    sb.writeln('🎯 **Keratometry (K) Optical Evaluation**\n');
    sb.writeln('• **Flat K (K₁)**: `${k.flatK.toStringAsFixed(2)} D @ ${k.flatAxis}°` (Radius: ${k.flatRadiusMm.toStringAsFixed(2)} mm)');
    sb.writeln('• **Steep K (K₂)**: `${k.steepK.toStringAsFixed(2)} D @ ${k.steepAxis}°` (Radius: ${k.steepRadiusMm.toStringAsFixed(2)} mm)');
    sb.writeln('• **Corneal Astigmatism (ΔK)**: **${k.deltaK.toStringAsFixed(2)} D**');
    sb.writeln('• **Astigmatism Class**: ${k.astigmatismType.title}');
    sb.writeln('• **Orthogonality**: ${k.isOrthogonal ? "✅ Orthogonal (90°)" : "⚠️ Non-Orthogonal (${k.axisSeparation}° - Irregular!)"}');
    sb.writeln('• **Javal Predicted Spectacle Cyl**: `${k.javalSpectacleCylinder.toStringAsFixed(2)} DC × ${k.javalSpectacleAxis}°`');
    sb.writeln('• **Recommended CL Base Curve (Fit-on-K)**: ${k.recommendedClBaseCurveMm.toStringAsFixed(1)} mm\n');

    return OptiBotMessage(
      text: sb.toString(),
      isBot: true,
      timestamp: DateTime.now(),
      options: const [
        OptiBotChoiceOption(label: '🎯 Launch K Readings Variation Finder', payload: 'open keratometry tool', iconEmoji: '🎯', routeToOpen: '/tools/keratometry'),
        OptiBotChoiceOption(label: '❓ Explain Javal\'s Rule Optics', payload: 'explain javal rule', iconEmoji: '❓'),
        OptiBotChoiceOption(label: '⚡ Test My Astigmatism Knowledge', payload: 'test me', iconEmoji: '⚡'),
      ],
    );
  }

  // ── Socratic Decision Tree Engine ─────────────────────────────────────────

  OptiBotMessage _startRandomSocraticCase() {
    final trees = (_dialogueTrees['trees'] as List<dynamic>?) ?? [];
    if (trees.isEmpty) {
      return _msg('Socratic clinical cases are being updated. In the meantime, try asking about transposition, BVD, or Prentice\'s rule!');
    }

    final randTree = trees[DateTime.now().millisecond % trees.length] as Map<String, dynamic>;
    _activeTree = randTree;
    _treeStep = 0;
    _state = OptiBotState.socraticTreeActive;

    final options = (randTree['options'] as List<dynamic>).map((opt) {
      return OptiBotChoiceOption(
        label: opt['label'] as String,
        payload: opt['payload'] as String,
        iconEmoji: '🩺',
      );
    }).toList();

    return OptiBotMessage(
      text: '${randTree['title']}\n\n${randTree['initialPrompt']}',
      isBot: true,
      timestamp: DateTime.now(),
      options: options,
    );
  }

  List<OptiBotMessage>? _handleSocraticResponse(String userChoice) {
    if (_activeTree == null) return null;

    final normChoice = userChoice.toLowerCase();

    if (_treeStep == 0) {
      final options = (_activeTree!['options'] as List<dynamic>);
      for (final opt in options) {
        final label = (opt['label'] as String).toLowerCase();
        final payload = (opt['payload'] as String).toLowerCase();
        if (normChoice.contains(label) || normChoice.contains(payload) || payload.contains(normChoice)) {
          final isCorrect = opt['isCorrect'] as bool;
          final feedback = opt['feedback'] as String;

          if (isCorrect && opt['followUpPrompt'] != null) {
            _treeStep = 1;
            final followUpOptions = (opt['followUpOptions'] as List<dynamic>).map((fo) {
              return OptiBotChoiceOption(
                label: fo['label'] as String,
                payload: fo['payload'] as String,
                iconEmoji: '🌟',
              );
            }).toList();

            return [
              _msg(feedback),
              _msg(
                '🤔 **Follow-Up Clinical Question:**\n\n${opt['followUpPrompt']}',
                options: followUpOptions,
              ),
            ];
          } else {
            if (isCorrect) _state = OptiBotState.idle;
            return [_msg(feedback)];
          }
        }
      }
    } else if (_treeStep == 1) {
      _state = OptiBotState.idle;
      _activeTree = null;
      _treeStep = 0;

      return [
        _msg(
          '🎉 **Socratic Case Completed!** Excellent clinical reasoning, $_studentName!\n\nWould you like another case mystery or a quick calculation drill?',
          options: const [
            OptiBotChoiceOption(label: '🎯 Another Clinical Mystery', payload: 'start clinical mystery', iconEmoji: '🎯'),
            OptiBotChoiceOption(label: '⚡ Test My Speed', payload: 'test me', iconEmoji: '⚡'),
            OptiBotChoiceOption(label: '📐 Launch Calculator', payload: 'open calculator', iconEmoji: '📐', routeToOpen: '/calculator'),
          ],
        ),
      ];
    }

    return null;
  }

  // ── Intent Classifier ─────────────────────────────────────────────────────

  OptiBotIntent _classify(String input) {
    if (_matchesAny(input, ['hi', 'hello', 'hey', 'good morning', 'good evening', 'howdy', 'hola', 'start'])) {
      return OptiBotIntent.greeting;
    }
    if (_matchesAny(input, ['mystery', 'socratic', 'clinical case', 'case study', 'solve a case', 'patient case'])) {
      return OptiBotIntent.startSocraticCase;
    }
    if (_matchesAny(input, ['keratometry', 'k readings', 'corneal astigmatism', 'javal', 'wtr', 'atr', 'flat k', 'steep k', 'corneal curvature'])) {
      return OptiBotIntent.askExplain;
    }
    if (_matchesAny(input, ['prentice', 'prism', 'wavefront', 'zernike', 'bvd', 'vertex', 'abbe', 'pantoscopic', 'tilt', 'knapp', 'aniseikonia', 'sturm', 'clc', 'conoid', 'jump', 'bifocal', 'progressive', 'pal', 'minkwitz', 'ridley', 'aphakia', 'visual acuity', 'logmar', 'snellen', 'etdrs', 'accommodation', 'hofstetter', 'near add', 'presbyopia', 'ac/a', 'aca ratio', 'heterophoria', 'iop', 'cct', 'pachymetry', 'goldmann', 'tonometry'])) {
      return OptiBotIntent.askExplain;
    }
    if (_matchesAny(input, ['explain', 'what is', 'what are', 'tell me about', 'describe', 'define', 'meaning of'])) {
      return OptiBotIntent.askExplain;
    }
    if (_matchesAny(input, ['example', 'show me', 'demonstrate', 'worked example', 'walk through', 'walkthrough'])) {
      return OptiBotIntent.askExample;
    }
    if (_matchesAny(input, ['why', 'reason', 'because', 'how does', 'why do we', 'what\'s the point'])) {
      return OptiBotIntent.askWhyRule;
    }
    if (_matchesAny(input, ['test me', 'quiz me', 'give me a question', 'practice', 'drill me', 'ask me'])) {
      return OptiBotIntent.requestTest;
    }
    if (_matchesAny(input, ['hint', 'help', 'clue', 'stuck', 'i don\'t know', 'i\'m lost', 'not sure'])) {
      return OptiBotIntent.requestHint;
    }
    if (_matchesAny(input, ['confused', 'don\'t understand', 'don\'t get it', 'hard', 'difficult', 'struggling'])) {
      return OptiBotIntent.reportConfused;
    }
    if (_matchesAny(input, ['mistake', 'error', 'wrong', 'keep getting', 'always fail', 'keep failing'])) {
      return OptiBotIntent.reportMistake;
    }
    if (_matchesAny(input, ['patient', 'clinic', 'clinical', 'real world', 'dispensing', 'lab'])) {
      return OptiBotIntent.askClinical;
    }
    if (_matchesAny(input, ['formula', 'equation', 'calculation', 'rule', 'steps', 'how to calculate'])) {
      return OptiBotIntent.askFormula;
    }
    if (_matchesAny(input, ['thanks', 'thank you', 'great', 'awesome', 'cool', 'nice', 'good job'])) {
      return OptiBotIntent.smallTalk;
    }
    return OptiBotIntent.unknown;
  }

  bool _matchesAny(String input, List<String> keywords) =>
      keywords.any((k) => input.contains(k));

  // ── Response Generators ───────────────────────────────────────────────────

  String _greetingResponse() {
    return 'Welcome to OptiBot Clinical Rounds, $_studentName! 🎓\n\nI am your 100% offline ophthalmic intelligence engine. You can:\n• **Type or paste any prescription** (e.g. `+2.00 / -1.50 x 90`) for instant optical analysis\n• **Enter Keratometry readings** (e.g. `43.00 @ 180 / 44.50 @ 90`) for Javal & WTR/ATR breakdown\n• Ask me about optical principles or tap an option below:';
  }

  String _lookupExplanation(String topic) {
    for (final entry in _conceptsQA.entries) {
      if (topic.contains(entry.key.toLowerCase()) || entry.key.toLowerCase().contains(topic)) {
        return '📚 **${entry.key.toUpperCase()}**\n\n${entry.value}';
      }
    }
    return _builtInExplain(topic);
  }

  String _builtInExplain(String topic) {
    if (topic.contains('keratometry') || topic.contains('javal') || topic.contains('corneal astigmatism')) {
      return '🎯 **Keratometry (K Readings) & Javal\'s Rule:**\n\n'
          'Keratometry measures anterior corneal curvature using standard index **n = 1.3375**:\n'
          '• **r (mm) = 337.5 / K (D)**\n'
          '• **Corneal Astigmatism (ΔK) = |K₂ − K₁|**\n\n'
          '**Orientation Classification:**\n'
          '• **With-The-Rule (WTR)**: Steepest meridian is vertical (60°–120°).\n'
          '• **Against-The-Rule (ATR)**: Steepest meridian is horizontal (150°–180° or 1°–30°).\n\n'
          '**Javal’s Rule for Spectacle Cylinder:**\n'
          'Spectacle Cyl = 1.25 × ΔK − 0.50 D ATR (accounting for the crystalline lens\'s physiological −0.50 DC × 90° internal astigmatism)!';
    }
    if (topic.contains('prentice') || topic.contains('prism')) {
      return '📐 **Prentice\'s Rule:**\n\n'
          '**Δ = c × F**\n\n'
          'Where **c** is decentration in centimetres (cm = mm / 10), and **F** is dioptric power.\n\n'
          '• **Plus Lens:** base-to-base; decentering shifts the optical base **toward** the direction of decentration (Decentered Out → Base Out).\n'
          '• **Minus Lens:** apex-to-apex; decentering shifts the optical base **opposite** to the direction of decentration (Decentered Out → Base In).\n\n'
          'Decentering away from the pupillary center induces unwanted prism, causing asthenopia, spatial distortion, or diplopia!';
    }
    if (topic.contains('vertex') || topic.contains('bvd')) {
      return '📏 **Back Vertex Distance (BVD):**\n\n'
          '**F₂ = F₁ / (1 − d × F₁)**\n\n'
          'Where **d** is the vertex distance change in metres (e.g., 12mm = 0.012m).\n\n'
          '• **Minus lenses:** gain effective minus power as they move closer to the cornea. Therefore, contact lenses require **LESS minus** than spectacles.\n'
          '• **Plus lenses:** lose effective plus power as they move closer to the cornea. Therefore, contact lenses require **MORE plus** than spectacles.\n\n'
          'Clinically significant for all prescriptions exceeding ±4.00 D!';
    }
    if (topic.contains('transposition') || topic.contains('transpose')) {
      return '📚 **Transposition** is the process of converting a spectacle prescription between **plus cylinder** and **minus cylinder** notation without changing optical power:\n\n'
          '1️⃣ **New Sphere** = Original Sphere + Original Cylinder (algebraic sum)\n'
          '2️⃣ **New Cylinder** = Flip the sign (+ → −, or − → +)\n'
          '3️⃣ **New Axis** = Rotate by 90° (add 90° if ≤90°, subtract 90° if >90°)\n\n'
          'Try typing a prescription like `+3.00 / +1.50 x 75` to see the live breakdown!';
    }
    return '🤔 That\'s an intriguing optical inquiry! Try asking about: **transposition, keratometry, Javal\'s rule, axis, cylinder, spherical equivalent, toric surfacing, Prentice\'s rule, vertex distance, visual acuity, or AC/A ratio**, or tap an option below:';
  }

  String _lookupExample(String topic) {
    if (_workedExamples.isNotEmpty && _workedExamples.containsKey(topic)) {
      return _workedExamples[topic] as String;
    }
    return '✏️ **Worked Clinical Example: Transposition & SE**\n\n'
        '**Original Rx**: `+2.50 / −1.50 × 80°`\n\n'
        '1️⃣ **Step 1 (New Sphere)**: +2.50 + (−1.50) = **+1.00 DS**\n'
        '2️⃣ **Step 2 (New Cylinder)**: Flip sign −1.50 → **+1.50 DC**\n'
        '3️⃣ **Step 3 (New Axis)**: 80° ≤ 90° ➔ 80° + 90° = **170°**\n\n'
        '**Transposed Rx**: `+1.00 / +1.50 × 170°`\n'
        '**Spherical Equivalent**: +2.50 + (−1.50 ÷ 2) = **+1.75 DS**';
  }

  String _lookupWhy(String input) {
    return '💡 **Why do we flip the cylinder sign and rotate 90°?**\n\n'
        'The plus and minus cylinder forms are **two equivalent mathematical notations for the exact same physical lens**. The optical power in both principal orthogonal meridians remains identical.\n\n'
        'When you flip the cylinder sign, you shift your reference baseline from one principal meridian to the orthogonal meridian 90° away. Both forms create the exact same Conoid of Sturm at the retina!';
  }

  String _extractTopic(String input) {
    final lower = input.toLowerCase();
    for (final key in [
      'keratometry',
      'corneal astigmatism',
      'javal',
      'transposition',
      'spherical equivalent',
      'prentice',
      'vertex',
      'bvd',
      'sturm',
      'conoid',
      'axis',
      'cylinder',
      'sphere',
      'ac/a',
      'accommodation',
      'visual acuity',
      'logmar',
      'snellen',
      'cct',
      'iop',
      'pachymetry',
    ]) {
      if (lower.contains(key)) return key;
    }
    return input;
  }

  String _tip(String msg) => '💡 **Clinical Tip**: $msg';

  Map<String, dynamic> _generateTestQuestion() {
    final questions = [
      {
        'question': 'Transpose this ophthalmologist prescription to minus cylinder:\n**+2.00 / +1.50 × 75°**',
        'answer': '+3.50 / -1.50 x 165',
        'explanation': 'Step 1 (New Sphere): +2.00 + (+1.50) = +3.50 DS\nStep 2 (New Cylinder): Flip sign: −1.50 DC\nStep 3 (New Axis): 75° ≤ 90° ➔ 75° + 90° = 165°\nResult: +3.50 / −1.50 × 165°',
        'options': [
          const OptiBotChoiceOption(label: 'A. +3.50 / -1.50 × 165°', payload: '+3.50 / -1.50 x 165', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. +2.00 / -1.50 × 165°', payload: '+2.00 / -1.50 x 165', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. +3.50 / +1.50 × 75°', payload: '+3.50 / +1.50 x 75', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. +0.50 / -1.50 × 165°', payload: '+0.50 / -1.50 x 165', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'Transpose this minus-cylinder prescription to plus-cylinder form:\n**−3.50 / −2.00 × 120°**',
        'answer': '-5.50 / +2.00 x 30',
        'explanation': 'Step 1 (New Sphere): −3.50 + (−2.00) = −5.50 DS\nStep 2 (New Cylinder): Flip sign: +2.00 DC\nStep 3 (New Axis): 120° > 90° ➔ 120° − 90° = 30°\nResult: −5.50 / +2.00 × 30°',
        'options': [
          const OptiBotChoiceOption(label: 'A. -5.50 / +2.00 × 30°', payload: '-5.50 / +2.00 x 30', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. -1.50 / +2.00 × 30°', payload: '-1.50 / +2.00 x 30', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. -5.50 / -2.00 × 120°', payload: '-5.50 / -2.00 x 120', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. -3.50 / +2.00 × 30°', payload: '-3.50 / +2.00 x 30', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'What is the transposed form of this plano-cylinder lens:\n**Plano / −3.00 × 45°**?',
        'answer': '-3.00 / +3.00 x 135',
        'explanation': 'Step 1: 0.00 + (−3.00) = −3.00 DS\nStep 2: Flip sign: +3.00 DC\nStep 3: 45° + 90° = 135°\nResult: −3.00 / +3.00 × 135°',
        'options': [
          const OptiBotChoiceOption(label: 'A. -3.00 / +3.00 × 135°', payload: '-3.00 / +3.00 x 135', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. Plano / +3.00 × 135°', payload: 'Plano / +3.00 x 135', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. +3.00 / -3.00 × 135°', payload: '+3.00 / -3.00 x 135', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. -3.00 / -3.00 × 45°', payload: '-3.00 / -3.00 x 45', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'Transpose this boundary-axis prescription:\n**+1.00 / −1.00 × 90°**',
        'answer': '0.00 / +1.00 x 180',
        'explanation': 'Step 1: +1.00 + (−1.00) = Plano (0.00 DS)\nStep 2: Flip sign: +1.00 DC\nStep 3: Axis 90° ≤ 90° ➔ 90° + 90° = 180°\nResult: Plano / +1.00 × 180°',
        'options': [
          const OptiBotChoiceOption(label: 'A. Plano / +1.00 × 180°', payload: '0.00 / +1.00 x 180', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. +2.00 / +1.00 × 180°', payload: '+2.00 / +1.00 x 180', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. Plano / -1.00 × 180°', payload: '0.00 / -1.00 x 180', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. +1.00 / +1.00 × 90°', payload: '+1.00 / +1.00 x 90', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'What is the Spherical Equivalent (SE) of:\n**+4.00 / −2.00 × 90°**?',
        'answer': '+3.00',
        'explanation': 'SE = Sphere + (Cylinder ÷ 2) = +4.00 + (−1.00) = +3.00 DS (Places Circle of Least Confusion on retina)',
        'options': [
          const OptiBotChoiceOption(label: 'A. +3.00 DS', payload: '+3.00', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. +2.00 DS', payload: '+2.00', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. +3.50 DS', payload: '+3.50', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. +5.00 DS', payload: '+5.00', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'What is the Spherical Equivalent (SE) of:\n**−6.00 / −3.00 × 180°**?',
        'answer': '-7.50',
        'explanation': 'SE = Sphere + (Cylinder ÷ 2) = −6.00 + (−1.50) = −7.50 DS',
        'options': [
          const OptiBotChoiceOption(label: 'A. -7.50 DS', payload: '-7.50', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. -6.00 DS', payload: '-6.00', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. -9.00 DS', payload: '-9.00', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. -4.50 DS', payload: '-4.50', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'According to Prentice’s Rule, decentering a **+4.00 DS** lens temporally (outward) by **5 mm** in the right eye induces what prismatic effect?',
        'answer': '2.00 BO',
        'explanation': 'Δ = c × F = 0.5 cm × 4.00 D = 2.00Δ. A plus lens decentered temporally shifts the prism base outward ➔ 2.00Δ Base Out (BO).',
        'options': [
          const OptiBotChoiceOption(label: 'A. 2.00Δ Base Out (BO)', payload: '2.00 BO', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. 2.00Δ Base In (BI)', payload: '2.00 BI', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. 0.20Δ Base Out (BO)', payload: '0.20 BO', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. 4.00Δ Base Up (BU)', payload: '4.00 BU', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'According to Prentice’s Rule, decentering a **−5.00 DS** lens temporally (outward) by **4 mm** in the right eye induces what prismatic effect?',
        'answer': '2.00 BI',
        'explanation': 'Δ = c × F = 0.4 cm × 5.00 D = 2.00Δ. A minus lens behaves apex-to-apex; moving it outward shifts the base nasal to the pupil ➔ 2.00Δ Base In (BI)!',
        'options': [
          const OptiBotChoiceOption(label: 'A. 2.00Δ Base In (BI)', payload: '2.00 BI', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. 2.00Δ Base Out (BO)', payload: '2.00 BO', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. 1.25Δ Base In (BI)', payload: '1.25 BI', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. 2.00Δ Base Down (BD)', payload: '2.00 BD', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'A patient wears **−10.00 DS** spectacles at a 12 mm vertex distance. What contact lens power (BVD = 0 mm) is required?',
        'answer': '-9.00',
        'explanation': 'F_cl = F_spec / (1 − d × F_spec) = −10.00 / (1 − 0.012 × (−10.00)) = −10.00 / 1.12 = −8.93 D ➔ rounds to −9.00 DS.',
        'options': [
          const OptiBotChoiceOption(label: 'A. -9.00 DS', payload: '-9.00', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. -10.00 DS', payload: '-10.00', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. -11.25 DS', payload: '-11.25', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. -8.00 DS', payload: '-8.00', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'A patient’s keratometry readings are: **42.50 @ 180 / 44.50 @ 90**. What is the corneal astigmatism and classification?',
        'answer': '2.00 WTR',
        'explanation': 'ΔK = 44.50 − 42.50 = 2.00 D. Since the vertical meridian (90°) is the steepest, this is With-The-Rule (WTR) astigmatism.',
        'options': [
          const OptiBotChoiceOption(label: 'A. 2.00 D With-The-Rule (WTR)', payload: '2.00 WTR', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. 2.00 D Against-The-Rule (ATR)', payload: '2.00 ATR', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. 1.00 D Oblique Astigmatism', payload: '1.00 Oblique', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. Spherical Cornea', payload: 'Spherical', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'Using Javal’s Rule for With-The-Rule corneal astigmatism of **2.00 D**, what is the predicted spectacle cylinder?',
        'answer': '-2.00',
        'explanation': 'Javal’s Rule (WTR): Cyl = 1.25 × ΔK − 0.50 D ATR = 1.25(2.00) − 0.50 = 2.50 − 0.50 = −2.00 DC at the flat axis (180°).',
        'options': [
          const OptiBotChoiceOption(label: 'A. -2.00 DC × 180°', payload: '-2.00', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. -2.50 DC × 180°', payload: '-2.50', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. -1.50 DC × 90°', payload: '-1.50', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. -3.00 DC × 180°', payload: '-3.00', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'Under ANSI Z80.1 (2020), what is the allowable axis tolerance for a spectacle lens with a cylinder power of **−2.50 DC**?',
        'answer': '2',
        'explanation': 'For cylinder powers greater than 1.50 D, ANSI Z80.1 strictly permits an axis tolerance of only ±2°!',
        'options': [
          const OptiBotChoiceOption(label: 'A. ±2°', payload: '2', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. ±5°', payload: '5', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. ±7°', payload: '7', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. ±14°', payload: '14', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'Using Hofstetter’s formula, what is the expected amplitude of accommodation for a **40-year-old** patient?',
        'answer': '6.50',
        'explanation': 'Expected Amplitude = 18.5 − (0.30 × Age) = 18.5 − (0.30 × 40) = 18.5 − 12.0 = 6.50 D.',
        'options': [
          const OptiBotChoiceOption(label: 'A. 6.50 D', payload: '6.50', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. 5.00 D', payload: '5.00', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. 8.00 D', payload: '8.00', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. 3.50 D', payload: '3.50', iconEmoji: '🅳'),
        ],
      },
      {
        'question': 'In the Duochrome (bichrome) test, the patient reports that the **RED** background letters are clearer and sharper. What does this indicate?',
        'answer': 'add minus',
        'explanation': 'RAM-GAP rule: Red Add Minus, Green Add Plus. If Red is clearer, the focal plane lies posterior to the retina, requiring more MINUS power to shift it forward.',
        'options': [
          const OptiBotChoiceOption(label: 'A. Add Minus (Patient is under-minused/over-plused)', payload: 'add minus', iconEmoji: '🅰️'),
          const OptiBotChoiceOption(label: 'B. Add Plus (Patient is over-minused)', payload: 'add plus', iconEmoji: '🅱️'),
          const OptiBotChoiceOption(label: 'C. Endpoint reached (Emmetropic focus)', payload: 'endpoint', iconEmoji: '🅲'),
          const OptiBotChoiceOption(label: 'D. Patient has Red-Green color deficiency', payload: 'color blind', iconEmoji: '🅳'),
        ],
      },
    ];

    return questions[DateTime.now().millisecond % questions.length];
  }

  List<OptiBotMessage> _evaluateAnswer(String input) {
    if (_pendingAnswer == null) return [_msg(_unknownResponse(input))];

    final normUser = _cleanRxForComparison(input);
    final normAns = _cleanRxForComparison(_pendingAnswer!);

    final isCorrect = normUser.contains(normAns) || normAns.contains(normUser);

    _state = OptiBotState.idle;
    _pendingAnswer = null;
    _pendingOptions = null;

    if (isCorrect) {
      return [
        _msg(
          '🎉 **CORRECT! Outstanding work, $_studentName!** 🌟\n\n$_pendingExplanation',
          options: const [
            OptiBotChoiceOption(label: '⚡ Next Question', payload: 'test me', iconEmoji: '⚡'),
            OptiBotChoiceOption(label: '🎯 Socratic Mystery Case', payload: 'start clinical mystery', iconEmoji: '🎯'),
          ],
        ),
      ];
    } else {
      return [
        _msg(
          '🤔 **Not quite right, $_studentName.**\n\nHere is the step-by-step clinical solution:\n$_pendingExplanation',
          options: const [
            OptiBotChoiceOption(label: '🔄 Try Another Question', payload: 'test me', iconEmoji: '🔄'),
            OptiBotChoiceOption(label: '📚 Review Rules', payload: 'explain transposition', iconEmoji: '📚'),
          ],
        ),
      ];
    }
  }

  static String _cleanRxForComparison(String text) {
    return text
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('×', 'x')
        .replaceAll('*', 'x')
        .replaceAll('deg', '')
        .replaceAll('°', '')
        .replaceAll('ds', '')
        .replaceAll('dc', '')
        .replaceAll('baseout', 'bo')
        .replaceAll('basein', 'bi')
        .replaceAll('baseup', 'bu')
        .replaceAll('basedown', 'bd')
        .replaceAll('delta', '');
  }

  String _getHint(int level) {
    if (level == 1) return '💡 **Hint 1**: New Sphere = Original Sphere + Cylinder algebraically. Pay close attention to positive and negative signs!';
    if (level == 2) return '💡 **Hint 2**: Remember the 90° axis rule: if axis ≤ 90°, ADD 90°. If axis > 90°, SUBTRACT 90°. Valid axis must be between 1° and 180°.';
    return '💡 **Hint 3**: The cylinder magnitude NEVER changes — only its sign flips from + to − (or − to +)!';
  }

  String _confusedResponse(String input) {
    return '🤝 Don\'t worry at all, $_studentName! Transposition and optical calculations feel daunting at first, but they follow strict mathematical rules:\n\n'
        '1. **ADD**: Sphere + Cylinder = New Sphere\n'
        '2. **FLIP**: Invert the cylinder sign (+ becomes −, or − becomes +)\n'
        '3. **ROTATE**: Rotate the axis by 90° (±90°)\n\n'
        'Would you like a worked example or a Socratic mystery to practice?';
  }

  String _errorPatternAdvice() {
    if (_errorCounts.isNotEmpty) {
      final topError = _errorCounts.entries.first.key;
      return '🔍 **Your Identified Error Pattern**: $topError\n\n'
          'Remember to double-check algebraic signs and axis boundary rules (1°–180°).';
    }
    return '🔍 **Most Frequent Student Pitfalls:**\n\n'
        '1. **Axis Overflow**: Adding 90° to 120° giving 210° (Must subtract 90° to get 30°!).\n'
        '2. **Algebraic Sign Drop**: Forgetting that adding a negative cylinder reduces sphere power.\n'
        '3. **Prentice Direction Swap**: Decentering a plus lens temporally induces Base Out, not Base In!\n\n'
        'Keep practicing — your clinical intuition will solidify!';
  }

  String _lookupClinical(String input) {
    if (_clinicalContext.isNotEmpty && _clinicalContext.containsKey(input)) {
      return _clinicalContext[input] as String;
    }
    return '🏥 **Clinical Value of Optical Transposition:**\n\n'
        '• **Ophthalmologists** write in plus cylinder because phoropters and trial lens sets were historically manufactured with plus cylinders.\n'
        '• **Optometrists and Surfacing Labs** surface lenses in minus cylinder form because meniscus back-surface toric curves minimize peripheral oblique astigmatism.\n'
        'Transposition bridges the gap between surgical prescription and laboratory surfacing!';
  }

  String _lookupFormula(String input) {
    return '📐 **Core Ophthalmic Formulas Reference:**\n\n'
        '• **Transposition**: New Sphere = Sphere + Cyl, New Cyl = -Cyl, New Axis = Axis ± 90°\n'
        '• **Spherical Equivalent**: SE = Sphere + (Cyl / 2)\n'
        '• **Prentice\'s Rule**: Δ = c × F (c in cm, F in D)\n'
        '• **Vertex Distance**: F₂ = F₁ / (1 - d × F₁) (d in metres)\n'
        '• **Keratometry**: r = 337.5 / K (r in mm, K in D)\n'
        '• **Javal\'s Rule**: Spectacle Cyl = 1.25 ΔK - 0.50 D ATR';
  }

  String _smallTalkResponse(String input) {
    return 'You\'re very welcome, $_studentName! Always delighted to sharpen optical calculations together. What topic would you like to master next?';
  }

  String _unknownResponse(String input) {
    return '🤔 I didn\'t quite catch that optical concept. You can:\n'
        '• **Type any prescription** (e.g. `+2.00 / -1.50 x 90`)\n'
        '• **Type K readings** (e.g. `43.00 @ 180 / 44.50 @ 90`)\n'
        '• Or choose from the options below:';
  }

  String getDailyTip() {
    if (_dailyTips.isNotEmpty) {
      return _dailyTips[DateTime.now().second % _dailyTips.length];
    }
    return _builtInTips[DateTime.now().second % _builtInTips.length];
  }

  List<OptiBotMessage> get history => List.unmodifiable(_history);

  OptiBotMessage _msg(String text, {List<OptiBotChoiceOption>? options, Prescription? parsedRx}) => OptiBotMessage(
        text: text,
        isBot: true,
        timestamp: DateTime.now(),
        options: options,
        parsedRx: parsedRx,
      );

  static const Map<String, String> _builtInConcepts = {
    'transposition': 'Converting between plus and minus cylinder notation without changing lens power: (1) ADD Sphere + Cyl, (2) FLIP Cyl sign, (3) ROTATE Axis ±90°.',
    'the 3 golden rules': 'Rule 1: ADD (Algebraic sum of Sphere and Cylinder), Rule 2: FLIP (Invert cylinder sign), Rule 3: ROTATE (Orthogonal axis rotation by 90°, bounded 1°–180°).',
    'dual eye transposition': 'Simultaneous OD & OS transposition ensures binocular optical balance, axis symmetry checking, and flags anisometropia (>2.00 D disparity).',
    'how to read rx': 'Prescription components: OD (Right Eye), OS (Left Eye), SPH (Myopia - / Hyperopia +), CYL (Astigmatism), AXIS (1°–180°), ADD (Reading power), PRISM & BASE (Binocular alignment), PD (Pupillary distance mm).',
    'spherical equivalent': 'SE = Sphere + Cylinder/2. Places the circle of least confusion on the retina.',
    'keratometry': 'Measures anterior corneal curvature (r = 337.5 / K). ΔK = |K2 - K1|. Javal: Cyl = 1.25ΔK - 0.50 ATR.',
    'prentice rule': 'Prentice\'s Rule: Δ = c × F (c in cm, F in D). Unintended decentration induces prism causing asthenopia.',
    'vertex distance': 'Power compensation when moving lens closer to/farther from eye: F2 = F1 / (1 - d × F1). Minus lenses need less minus in contact lenses; plus lenses need more plus.',
    'hofstetter': 'Hofstetter formulas for amplitude of accommodation: Expected = 18.5 - 0.3*Age; Minimum = 15 - 0.25*Age; Maximum = 25 - 0.4*Age.',
    'ac/a ratio': 'Accommodative Convergence to Accommodation ratio (normal 4:1). Quantifies convergence prism diopters per diopter of accommodation.',
    'cct and iop': 'Central corneal thickness (CCT) impacts Goldmann tonometry (GAT). Thin corneas (<520 μm) underestimate IOP; thick corneas (>580 μm) overestimate IOP.',
    'pinhole acuity': '1.0–1.2mm pinhole blocks peripheral aberrations. Improvement indicates optical/refractive error; lack of improvement indicates amblyopia or ocular pathology.',
  };

  static const List<String> _builtInTips = [
    'Remember the mnemonic: ADD, FLIP, ROTATE — the three laws of simple transposition!',
    'Always verify your axis is strictly between 1° and 180° in standard TABO notation.',
    'Javal’s Rule accounts for the crystalline lens producing ~0.50 D of physiological ATR astigmatism.',
    'Prentice Rule: Moving a plus lens out induces Base Out; moving a minus lens out induces Base In!',
    'Inter-eye K reading asymmetry > 1.00 D is the earliest clinical warning sign for suspect keratoconus.',
  ];
}
