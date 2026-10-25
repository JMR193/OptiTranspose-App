import 'dart:convert';
import 'package:flutter/services.dart';

/// Intent categories recognized by OptiBot
enum OptiBotIntent {
  greeting,
  askExplain,
  askExample,
  askWhyRule,
  requestTest,
  requestHint,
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
  askingFollowUp,
  clinicalStory,
  reviewingError,
}

/// A single OptiBot message
class OptiBotMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;
  final OptiBotAction? action; // optional UI action to trigger

  const OptiBotMessage({
    required this.text,
    required this.isBot,
    required this.timestamp,
    this.action,
  });
}

enum OptiBotAction { showOpticalCross, openLesson, openQuiz, openDailyTask }

/// The complete pre-coded AI teacher engine
/// Runs 100% offline in pure Dart — no internet, no API keys, no downloads.
class OptiBotEngine {
  static final OptiBotEngine instance = OptiBotEngine._();
  OptiBotEngine._();

  // ── State ─────────────────────────────────────────────────────────────────
  OptiBotState _state = OptiBotState.idle;
  final List<OptiBotMessage> _history = [];
  String _studentName = 'Student';
  int _difficultyBand = 1;
  String _personality = 'friendly'; // friendly | formal | strict
  Map<String, int> _errorCounts = {}; // errorCode → count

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
  int _hintLevel = 0;

  /// Initialize engine and load knowledge base from assets
  Future<void> initialize({
    required String studentName,
    required int difficultyBand,
    required String personality,
    Map<String, int>? errorCounts,
  }) async {
    _studentName = studentName;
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
      // Fallback: use built-in responses if assets not available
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

  /// Process a user message and return OptiBot's response(s)
  Future<List<OptiBotMessage>> respond(String userInput) async {
    final intent = _classify(userInput.toLowerCase().trim());
    final responses = <OptiBotMessage>[];

    switch (intent) {
      case OptiBotIntent.greeting:
        responses.add(_msg(_greetingResponse()));
        _state = OptiBotState.greeting;
        break;

      case OptiBotIntent.askExplain:
        final topic = _extractTopic(userInput);
        final explanation = _lookupExplanation(topic);
        _state = OptiBotState.explaining;
        responses.add(_msg(explanation));
        // Follow-up: ask if they want an example
        await Future.delayed(const Duration(milliseconds: 600));
        responses.add(_msg(_followUp('Would you like to see a worked example for this? Just say "show example"!')));
        break;

      case OptiBotIntent.askExample:
        final topic = _extractTopic(userInput);
        final example = _lookupExample(topic);
        responses.add(_msg(example));
        _state = OptiBotState.givingExample;
        await Future.delayed(const Duration(milliseconds: 500));
        responses.add(_msg(_followUp('Want me to test you on this now? Say "test me" when ready!')));
        break;

      case OptiBotIntent.askWhyRule:
        final why = _lookupWhy(userInput);
        responses.add(_msg(why));
        break;

      case OptiBotIntent.requestTest:
        final q = _generateTestQuestion();
        _pendingQuestion = q['question'];
        _pendingAnswer = q['answer'];
        _pendingExplanation = q['explanation'];
        _hintLevel = 0;
        _state = OptiBotState.awaitingAnswer;
        responses.add(_msg('🧪 Test time, $_studentName! Here\'s your question:\n\n${q['question']}\n\nTake your time and type your answer!'));
        break;

      case OptiBotIntent.requestHint:
        if (_state == OptiBotState.awaitingAnswer && _pendingQuestion != null) {
          _hintLevel++;
          final hint = _getHint(_hintLevel);
          _state = _hintLevel >= 3 ? OptiBotState.hinting3 : OptiBotState.hinting2;
          responses.add(_msg(hint));
        } else {
          responses.add(_msg(_tip('I\'ll give you hints when you\'re working on a question! Try "test me" first.')));
        }
        break;

      case OptiBotIntent.reportConfused:
        responses.add(_msg(_confusedResponse(userInput)));
        _state = OptiBotState.explaining;
        break;

      case OptiBotIntent.reportMistake:
        final errorAdvice = _errorPatternAdvice();
        responses.add(_msg(errorAdvice));
        break;

      case OptiBotIntent.askClinical:
        final clinical = _lookupClinical(userInput);
        responses.add(_msg(clinical));
        break;

      case OptiBotIntent.askFormula:
        final formula = _lookupFormula(userInput);
        responses.add(_msg(formula));
        break;

      case OptiBotIntent.smallTalk:
        responses.add(_msg(_smallTalkResponse(userInput)));
        break;

      case OptiBotIntent.unknown:
        if (_state == OptiBotState.awaitingAnswer && _pendingAnswer != null) {
          // Treat any input as a potential answer
          final evaluation = _evaluateAnswer(userInput);
          responses.addAll(evaluation);
        } else {
          responses.add(_msg(_unknownResponse(userInput)));
        }
        break;
    }

    _history.addAll(responses);
    return responses;
  }

  /// Get a proactive message based on student context
  String getProactiveMessage({int daysSinceLastSession = 0, int streakDays = 0, List<String>? weakAreas}) {
    if (daysSinceLastSession >= 3) {
      return '👋 Hey $_studentName! It\'s been a few days. Let\'s get back on track — even 5 minutes of practice makes a difference. Ready for a quick session?';
    }
    if (daysSinceLastSession == 2) {
      return '⚠️ Your streak is at risk, $_studentName! You missed yesterday. Complete today\'s session to keep it going!';
    }
    if (weakAreas != null && weakAreas.isNotEmpty) {
      return '🎯 I\'ve noticed you\'re struggling with ${weakAreas.first}. I\'ve prepared a special drill session just for that. Shall we tackle it now?';
    }
    if (streakDays > 0 && streakDays % 7 == 0) {
      return '🔥 $streakDays-day streak! You\'re crushing it, $_studentName! Today\'s session has a special bonus challenge for you.';
    }
    return _getDailyTip();
  }

  /// Get a daily tip (rotates based on day of year)
  String getDailyTip() => _getDailyTip();

  List<OptiBotMessage> get history => List.unmodifiable(_history);

  void updateStudentContext({
    String? name,
    int? band,
    String? personality,
    Map<String, int>? errorCounts,
  }) {
    if (name != null) _studentName = name;
    if (band != null) _difficultyBand = band;
    if (personality != null) _personality = personality;
    if (errorCounts != null) _errorCounts = errorCounts;
  }

  // ── Intent Classifier (keyword + pattern matching) ───────────────────────

  OptiBotIntent _classify(String input) {
    if (_matchesAny(input, ['hi', 'hello', 'hey', 'good morning', 'good evening', 'howdy', 'hola'])) {
      return OptiBotIntent.greeting;
    }
    if (_matchesAny(input, ['prentice', 'prism', 'wavefront', 'zernike', 'bvd', 'vertex', 'abbe', 'pantoscopic', 'tilt', 'knapp', 'aniseikonia', 'sturm', 'clc', 'conoid', 'jump', 'bifocal', 'progressive', 'pal', 'minkwitz', 'ridley', 'aphakia', 'best form', 'tscherning', 'wollaston', 'visual acuity', 'logmar', 'snellen', 'etdrs', 'accommodation', 'hofstetter', 'near add', 'presbyopia', 'ac/a', 'aca ratio', 'heterophoria', 'iop', 'cct', 'pachymetry', 'goldmann', 'tonometry'])) {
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
    if (_matchesAny(input, ['patient', 'clinic', 'clinical', 'real world', 'practice', 'dispensing', 'lab'])) {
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
    final greetings = [
      'Welcome to OptiBot Clinical Rounds, $_studentName! 🎓 Ready to master spectacle and toric optics? Ask me about transposition, Prentice\'s rule, BVD, or say "test me" to drill!',
      'Good day, $_studentName! 👁️ As your clinical optics mentor, I\'m here to clarify any prescription dilemmas. What optical concept shall we explore today?',
      'Hello colleague $_studentName! 🔬 Eager to sharpen your optometric calculations? Ask me about transposition formulas, historical lenses, or say "test me" for a quiz!',
    ];
    return greetings[DateTime.now().second % greetings.length];
  }

  String _lookupExplanation(String topic) {
    // Search knowledge base
    for (final entry in _conceptsQA.entries) {
      if (topic.contains(entry.key.toLowerCase()) ||
          entry.key.toLowerCase().contains(topic)) {
        return '📚 **${entry.key}**\n\n${entry.value}';
      }
    }
    // Built-in fallback explanations
    return _builtInExplain(topic);
  }

  String _builtInExplain(String topic) {
    if (topic.contains('prentice') || topic.contains('prism')) {
      return '📐 **Prentice\'s Rule:**\n\n'
          '**Δ = c × F**\n\n'
          'Where **c** is decentration in centimetres (cm = mm / 10), and **F** is dioptric power.\n\n'
          '• **Plus Lens:** behaves base-to-base; decentering shifts the optical base **toward** the direction of decentration.\n'
          '• **Minus Lens:** behaves apex-to-apex; decentering shifts the optical base **opposite** to the direction of decentration.\n\n'
          'Decentering a lens away from the patient\'s pupillary center induces unwanted prism, causing asthenopia, spatial distortion, or diplopia!';
    }
    if (topic.contains('vertex') || topic.contains('bvd')) {
      return '📏 **Back Vertex Distance (BVD):**\n\n'
          '**F₂ = F₁ / (1 − d × F₁)**\n\n'
          'Where **d** is the vertex distance change in metres (e.g., 12mm = 0.012m).\n\n'
          '• **Minus lenses:** gain effective minus power as they move closer to the cornea. Therefore, contact lenses require **LESS minus** than spectacles.\n'
          '• **Plus lenses:** lose effective plus power as they move closer to the cornea. Therefore, contact lenses require **MORE plus** than spectacles.\n\n'
          'Clinically significant for all prescriptions exceeding ±4.00 D!';
    }
    if (topic.contains('tilt') || topic.contains('pantoscopic') || topic.contains('martin')) {
      return '📐 **Pantoscopic Tilt & Martin\'s Formula:**\n\n'
          'Spectacle frames feature 8°–12° of pantoscopic tilt so the optical axis passes through the eye\'s center of rotation.\n\n'
          'When a lens is tilted by angle α:\n'
          '• **Induced Sphere:** ΔFs = F × [sin²(α) / (2n)]\n'
          '• **Induced Cylinder:** Fcyl = F × tan²(α) with cylinder axis parallel to the tilt axis (180°).\n\n'
          'Digital free-form surfacing calculates individualized compensations for tilt and wrap angle!';
    }
    if (topic.contains('wavefront') || topic.contains('zernike') || topic.contains('aberration')) {
      return '🌌 **Wavefront Optics & Zernike Polynomials:**\n\n'
          'Wavefront aberrometry maps optical path differences (OPD) using orthogonal Zernike polynomials:\n'
          '• **Lower-Order Aberrations (LOAs):** 2nd radial order — Defocus (Z_2^0) and Astigmatism (Z_2^±2). These are 100% correctable by standard spectacle spherocylinders.\n'
          '• **Higher-Order Aberrations (HOAs):** 3rd order Coma (Z_3^±1) & Trefoil (Z_3^±3), 4th order Spherical Aberration (Z_4^0). These cause halo, glare, and starbursts and cannot be corrected by standard spectacles!';
    }
    if (topic.contains('transposition') || topic.contains('transpose')) {
      return '📚 **Transposition** is the process of converting a spectacle prescription between **plus cylinder** and **minus cylinder** notation without changing the actual optical power of the lens.\n\n'
          'The three steps are:\n'
          '1️⃣ **New Sphere** = Original Sphere + Original Cylinder (algebraic sum)\n'
          '2️⃣ **New Cylinder** = Flip the sign (+ → −, or − → +)\n'
          '3️⃣ **New Axis** = Rotate by 90° (add 90° if ≤90°, subtract 90° if >90°)\n\n'
          'Would you like a worked example?';
    }
    if (topic.contains('axis')) {
      return '📐 **The Axis** tells us the **orientation** of the cylindrical component of a lens — it\'s measured in degrees from 1° to 180°.\n\n'
          'In transposition, the axis always rotates by **exactly 90°**. This is because the two principal meridians of a spherocylindrical lens are always perpendicular to each other.\n\n'
          '📌 Rule: If axis ≤ 90°, add 90°. If axis > 90°, subtract 90°. The result must always stay between 1° and 180°.';
    }
    if (topic.contains('spherical equivalent') || topic.contains('se')) {
      return '📊 **Spherical Equivalent (SE)** = Sphere + (Cylinder ÷ 2)\n\n'
          'It represents the overall power of the lens as a single sphere value — placing the circle of least confusion on the retina.\n\n'
          '**Example:** +2.00 / −1.50 × 90\n'
          'SE = +2.00 + (−1.50 / 2) = +2.00 − 0.75 = **+1.25 DS**\n\n'
          'The axis is discarded — SE has no direction component.';
    }
    if (topic.contains('toric')) {
      return '🔩 **Toric Transposition** is used in **lens manufacturing** to describe the actual surface curves of a lens blank.\n\n'
          'Starting from the minus cylinder form:\n'
          '• **Base curve** = Sphere power (power at the sphere meridian)\n'
          '• **Cross curve** = Sphere + Cylinder (power at the cylinder meridian)\n'
          '• The two meridians are always 90° apart.\n\n'
          'This is critical when ordering from an ophthalmic lab.';
    }
    if (topic.contains('cylinder') || topic.contains('cyl')) {
      return '🔵 The **Cylinder** component corrects astigmatism — it adds power in only one meridian.\n\n'
          '• **Plus cylinder** notation: used by ophthalmologists\n'
          '• **Minus cylinder** notation: used by optometrists and optical labs\n\n'
          'In transposition, we simply **flip the sign** — the magnitude stays the same.\n'
          'e.g. +2.00 becomes −2.00, and −1.50 becomes +1.50.';
    }
    if (topic.contains('visual acuity') || topic.contains('logmar') || topic.contains('snellen') || topic.contains('etdrs')) {
      return '👁️ **Visual Acuity & Scientific Conventions:**\n\n'
          '• **logMAR = −log₁₀(Decimal Acuity)**: The gold standard in ophthalmic clinical research. Each line represents 0.1 logMAR (5 letters on an ETDRS chart).\n'
          '• **ETDRS Score**: Score = 85 − (50 × logMAR). 20/20 corresponds to exactly 85 letters (0.00 logMAR).\n'
          '• **Low Vision Equivalents (Schulze-Bonsel / Moussa conventions)**:\n'
          '  - Counting Fingers (CF): 1.98 logMAR (20/1900)\n'
          '  - Hand Motion (HM): 2.28 logMAR (20/3800)\n'
          '  - Light Perception (LP): 2.70 logMAR\n'
          '  - No Light Perception (NLP): 3.00 logMAR\n\n'
          'Use the **Visual Acuity Converter** tool in the Clinical Tools hub to convert between all 4 scales!';
    }
    if (topic.contains('accommodation') || topic.contains('hofstetter') || topic.contains('near add') || topic.contains('presbyopia')) {
      return '📖 **Accommodative Amplitude & Hofstetter Formulas (1950):**\n\n'
          '• **Minimum Amplitude** = 15 − (0.25 × Age)\n'
          '• **Expected Amplitude** = 18.5 − (0.30 × Age)\n'
          '• **Maximum Amplitude** = 25 − (0.40 × Age)\n\n'
          '**Half-Amplitude in Reserve Rule (Sheard):**\n'
          'Patients experience severe eyestrain and asthenopia if they exert more than 50% of their total amplitude for sustained near tasks.\n'
          '**Prescribed Near Add = Demand − (Amplitude / 2)** (rounded to standard +0.25 D steps).\n\n'
          'Check the **Accommodation & Add** clinical tool to test push-up amplitude values!';
    }
    if (topic.contains('ac/a') || topic.contains('aca') || topic.contains('heterophoria') || topic.contains('convergence')) {
      return '🎯 **AC/A Ratio (Accommodative Convergence / Accommodation):**\n\n'
          'Quantifies the prism diopters (Δ) of convergence induced by each 1.00 D of accommodation exerted.\n\n'
          '• **Gradient AC/A** = (Phoria_Lens − Phoria_Baseline) / Power_Lens (typically measured with +1.00 D or −1.00 D lenses at 40cm).\n'
          '• **Calculated AC/A** = IPD(cm) + [Distance(m) × (Near Phoria − Dist Phoria)]. (Exo = −, Eso = +).\n'
          '• **Normal Range:** 4:1 to 6:1 Δ/D.\n'
          '• **High AC/A (>6:1):** Convergence Excess (esophoria worse at near) or Divergence Excess.\n'
          '• **Low AC/A (<3:1):** Convergence Insufficiency (exophoria worse at near) — responds excellently to orthoptic vision therapy!';
    }
    if (topic.contains('iop') || topic.contains('cct') || topic.contains('pachymetry') || topic.contains('goldmann') || topic.contains('tonometry')) {
      return '🩺 **Corneal Pachymetry & IOP Tonometry Correction:**\n\n'
          'Goldmann Applanation Tonometry (GAT) is calibrated for an assumed central corneal thickness (CCT) of **520–545 μm**.\n\n'
          '• **Thin Cornea (<520 μm):** Underestimates true intraocular pressure! True IOP is HIGHER than measured, placing the patient at unrecognised risk for glaucoma progression.\n'
          '• **Thick Cornea (>560 μm):** Overestimates true IOP! The rigid cornea resists applanation, falsely elevating measured IOP (OHTS trial finding).\n\n'
          'Validated formulas:\n'
          '• **Ehlers Formula:** Correction = (545 − CCT) / 20 mmHg\n'
          '• **Dresdner Formula:** Correction = (550 − CCT) × 0.04 mmHg\n'
          '• **Kohlhaas Formula:** Adjusts for both corneal curvature (keratometry) and CCT!';
    }
    return '🤔 That\'s an intriguing optical inquiry! Try asking about: **transposition, axis, cylinder, spherical equivalent, toric surfacing, Prentice\'s rule, vertex distance, pantoscopic tilt, wavefront optics, visual acuity, accommodation, AC/A ratio, or corneal pachymetry & IOP**, or say "test me" to practice!';
  }

  String _lookupExample(String topic) {
    final examples = _workedExamples;
    for (final entry in examples.entries) {
      if (topic.contains(entry.key.toLowerCase())) {
        return '✏️ **Worked Example: ${entry.key}**\n\n${entry.value}';
      }
    }
    return _builtInExample(topic);
  }

  String _builtInExample(String topic) {
    return '✏️ **Example: Simple Transposition**\n\n'
        'Original Rx: **+3.50 / +2.00 × 140°**\n\n'
        '**Step 1 — New Sphere:**\n'
        '+3.50 + (+2.00) = **+5.50 D**\n\n'
        '**Step 2 — New Cylinder:**\n'
        'Flip sign: +2.00 → **−2.00 D**\n\n'
        '**Step 3 — New Axis:**\n'
        '140° > 90°, so subtract 90°: 140° − 90° = **50°**\n\n'
        '✅ **Result: +5.50 / −2.00 × 50°**\n\n'
        'Try transposing this yourself in the Calculator tab, then come back and say "test me"!';
  }

  String _lookupWhy(String input) {
    if (input.contains('axis') && (input.contains('90') || input.contains('rotate'))) {
      return '🧠 **Why do we rotate the axis by 90°?**\n\n'
          'A spherocylindrical lens has **two principal meridians** that are always perpendicular — at 90° to each other. One meridian has the sphere power, the other has the sphere + cylinder power.\n\n'
          'When we change from plus to minus cylinder (or vice versa), we\'re essentially **swapping which meridian is the reference**. Since they\'re 90° apart, the axis must shift by exactly 90°.\n\n'
          '🔬 Visualise it: draw an optical cross! The two arms are always perpendicular. Transposing just changes which arm you call "sphere" and which you call "sphere + cylinder".';
    }
    if (input.contains('why') && (input.contains('flip') || input.contains('sign'))) {
      return '💡 **Why do we flip the cylinder sign?**\n\n'
          'The plus and minus cylinder forms are **two equivalent ways to write the same lens power**. The actual optical power in both meridians stays identical.\n\n'
          'The sign flip ensures the **same total power** is maintained when you shift the reference meridian. Mathematically:\n'
          'If original = S / C × θ, then transposed = (S+C) / −C × (θ±90°)\n'
          'Both produce the same correction at the eye.';
    }
    if (input.contains('vertex') || input.contains('bvd') || input.contains('distance')) {
      return '📏 **Why does power change with Vertex Distance?**\n\n'
          'Light rays diverging from a minus lens must travel across the vertex space to reach the cornea. As a minus lens moves closer to the eye (e.g. from glasses to contact lenses), the diverging rays have less distance to spread out, effectively concentrating minus divergence into the eye. Hence, effective minus power increases, requiring **less minus** in contact lenses!\n\n'
          'Conversely, converging rays from a plus lens have less distance to converge, losing effective plus power at the cornea. Hence, contact lenses require **more plus** than spectacles!';
    }
    if (input.contains('prentice') || input.contains('prism') || input.contains('decentr')) {
      return '📐 **Why does decentration induce prism? (Prentice\'s Principle)**\n\n'
          'A spherical lens is geometrically equivalent to countless microscopic prisms joined together: plus lenses are joined base-to-base at the optical center, while minus lenses are joined apex-to-apex.\n\n'
          'When a patient looks away from the optical center by distance c, their line of sight passes through the prism-like flanks of the lens, bending light by Δ = c × F toward the prism base!';
    }
    if (input.contains('se') || input.contains('spherical equivalent') || input.contains('circle of least confusion')) {
      return '🎯 **Why does Spherical Equivalent equal Sphere + Cyl/2?**\n\n'
          'In astigmatic refraction, light forms the **Conoid of Sturm**, featuring two perpendicular focal lines separated by the Interval of Sturm.\n\n'
          'The **Circle of Least Confusion (CLC)** is the unique circular cross-section where the blurred horizontal and vertical rays have equal diameter, yielding the sharpest compromised image. Optically, the CLC lies exactly at the dioptric midpoint of the two focal lines: F_clc = F_sph + (F_cyl / 2)!';
    }
    return '🤔 Great question! The rules of transposition are rooted in how cylindrical lenses work. The key insight is that **plus and minus cylinder forms are optically identical** — they just use different reference meridians. Ask me specifically about the **axis rule**, **cylinder sign flip**, **vertex distance shift**, **Prentice decentration**, or **Spherical Equivalent** for detailed optical breakdowns!';
  }

  Map<String, dynamic> _generateTestQuestion() {
    final questions = [
      {
        'question': 'Transpose this prescription: **+2.00 / +1.50 × 75°**\n(Convert to minus cylinder form)\n\nEnter your answer as: Sphere / Cylinder × Axis',
        'answer': '+3.50 / -1.50 × 165',
        'explanation': 'Step 1: +2.00 + (+1.50) = +3.50 DS\nStep 2: +1.50 → −1.50 DC\nStep 3: 75° ≤ 90°, so 75° + 90° = 165°\nResult: +3.50 / −1.50 × 165°'
      },
      {
        'question': 'Transpose this prescription: **−1.50 / −2.00 × 120°**\n(Convert to plus cylinder form)',
        'answer': '-3.50 / +2.00 × 30',
        'explanation': 'Step 1: −1.50 + (−2.00) = −3.50 DS\nStep 2: −2.00 → +2.00 DC\nStep 3: 120° > 90°, so 120° − 90° = 30°\nResult: −3.50 / +2.00 × 30°'
      },
      {
        'question': 'What is the Spherical Equivalent of: **+4.00 / −2.00 × 90°**?',
        'answer': '+3.00',
        'explanation': 'SE = Sphere + (Cylinder ÷ 2)\nSE = +4.00 + (−2.00 ÷ 2)\nSE = +4.00 + (−1.00)\nSE = +3.00 DS'
      },
      {
        'question': 'Transpose: **plano / −3.00 × 45°**\n(Note: "plano" means 0.00 sphere)',
        'answer': '-3.00 / +3.00 × 135',
        'explanation': 'Step 1: 0.00 + (−3.00) = −3.00 DS\nStep 2: −3.00 → +3.00 DC\nStep 3: 45° ≤ 90°, so 45° + 90° = 135°\nResult: −3.00 / +3.00 × 135°'
      },
    ];

    final q = questions[DateTime.now().millisecondsSinceEpoch % questions.length];
    return q;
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
        .replaceAll('dc', '');
  }

  List<OptiBotMessage> _evaluateAnswer(String input) {
    if (_pendingAnswer == null) return [_msg(_unknownResponse(input))];

    final normUser = _cleanRxForComparison(input);
    final normAns = _cleanRxForComparison(_pendingAnswer!);

    // Exact match or user input contains the complete expected answer string
    final isCorrect = (normUser == normAns) || (normAns.length > 2 && normUser.contains(normAns));

    final results = <OptiBotMessage>[];

    if (isCorrect) {
      _state = OptiBotState.praising;
      results.add(_msg('✅ **Excellent work, $_studentName!** That\'s correct!\n\n${_pendingExplanation ?? ''}'));
      results.add(_msg(_praiseFollowUp()));
    } else {
      _state = OptiBotState.correcting;
      results.add(_msg('❌ Not quite. Let me walk you through it:\n\n${_pendingExplanation ?? ''}'));
      results.add(_msg('💪 Don\'t worry — making mistakes is how we learn. The explanation above shows exactly where to adjust. Want to try another similar question? Say "test me"!'));
    }

    _pendingQuestion = null;
    _pendingAnswer = null;
    _pendingExplanation = null;
    _hintLevel = 0;
    _state = OptiBotState.idle;

    return results;
  }

  String _getHint(int level) {
    switch (level) {
      case 1:
        return '💡 **Hint 1:** Think about the three steps of transposition. Which step are you on? Start with Step 1: what do you get when you algebraically add the sphere and cylinder?';
      case 2:
        return '💡 **Hint 2:** Remember — the sphere and cylinder are added algebraically (keeping signs). Then the cylinder sign is flipped. And finally the axis rotates by 90°. Work through each step one at a time.';
      case 3:
        return '💡 **Hint 3 (Final):** Here\'s the approach:\n1. New Sphere = Sphere + Cylinder\n2. New Cylinder = −(Original Cylinder)\n3. New Axis = Axis ± 90° (add if ≤90°, subtract if >90°)\n\nTry applying these now!';
      default:
        return '💡 I\'ve given you all the hints I can! Look at the step-by-step guide in the Learn tab for a visual walkthrough.';
    }
  }

  String _confusedResponse(String input) {
    return '😊 That\'s completely okay — transposition can feel tricky at first! Let me simplify it.\n\n'
        '🎯 **The Golden Rule:** Plus and minus cylinder forms are just two ways to write the same lens. We\'re not changing the power — just the notation.\n\n'
        '📝 **The 3 Steps (remember them as: ADD, FLIP, ROTATE):**\n'
        '1. **ADD** the sphere and cylinder algebraically → new sphere\n'
        '2. **FLIP** the cylinder sign → new cylinder\n'
        '3. **ROTATE** the axis by 90° → new axis\n\n'
        'Which step specifically is confusing you? I can dig deeper into any one of them!';
  }

  String _errorPatternAdvice() {
    final sorted = _errorCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sorted.isEmpty) {
      return '📊 I haven\'t tracked any specific errors yet. Complete a few quizzes and I\'ll analyse your patterns!';
    }

    final topError = sorted.first.key;
    final count = sorted.first.value;

    final advice = {
      'E001': '⚠️ You\'ve made **sphere addition errors** $count times. The most common mistake is forgetting to include the sign. Remember: +2.00 + (−1.50) = +0.50, NOT +3.50!',
      'E002': '⚠️ You\'ve **forgotten to flip the cylinder sign** $count times. Trick: if you started with +cyl, your answer must have −cyl. Use this as a quick check!',
      'E003': '⚠️ You\'ve had **axis overflow errors** $count times. Remember: if axis ≤ 90, ADD 90. If axis > 90, SUBTRACT 90. The result must always be 1–180°!',
      'E004': '⚠️ You\'re sometimes **going below 1° for the axis** $count times. If subtracting 90 gives 0 or negative, add 180 to correct it.',
    };

    return advice[topError] ??
        '📊 Your most frequent error type is "$topError" ($count times). Let\'s drill specifically on this in your next session!';
  }

  String _lookupClinical(String input) {
    for (final entry in _clinicalContext.entries) {
      if (input.contains(entry.key.toLowerCase())) {
        return '🏥 **Clinical Insight: ${entry.key}**\n\n${entry.value}';
      }
    }
    return '🏥 **Clinical Relevance of Transposition:**\n\n'
        '• Ophthalmologists typically write in **plus cylinder** notation\n'
        '• Optometrists and optical labs use **minus cylinder** notation\n'
        '• Getting it wrong means the patient receives an **incorrect lens**\n'
        '• Per ANSI Z80.1, axis tolerance can be as tight as ±2° for high cylinders\n'
        '• Even a 5° axis error can cause the patient to experience **headaches, visual distortion, or prismatic effect**\n\n'
        'This is why accuracy matters — it directly affects patient outcomes! 👁️';
  }

  String _lookupFormula(String input) {
    if (input.contains('prentice') || input.contains('prism')) {
      return '📐 **Prentice\'s Rule Formula:**\n\nΔ = c × F\n\n• Δ = Induced prismatic power (prism diopters)\n• c = Decentration in centimetres (cm = mm ÷ 10)\n• F = Dioptric lens power (D)';
    }
    if (input.contains('tilt') || input.contains('pantoscopic') || input.contains('martin')) {
      return '📐 **Martin\'s Tilt Formulas:**\n\n• Induced Sphere: ΔFs = F × [sin²(α) / (2n)]\n• Induced Cylinder: Fcyl = F × tan²(α)\nWhere α is the pantoscopic tilt angle, and n is the refractive index.';
    }
    if (input.contains('spherical equivalent') || input.contains('se')) {
      return '📐 **Spherical Equivalent Formula:**\n\nSE = Sphere + (Cylinder ÷ 2)\n\nNote: Axis is discarded.';
    }
    if (input.contains('vertex')) {
      return '📐 **Vertex Distance Formula:**\n\nF₂ = F₁ / (1 − d × F₁)\n\nWhere d = vertex distance in metres (e.g. 12mm = 0.012m)';
    }
    if (input.contains('oblique') || input.contains('cross')) {
      return '📐 **Power in Oblique Meridian:**\n\nDt = Ds + Dc × sin²(θ)\n\nWhere θ = angle between cylinder axis and the meridian of interest.';
    }
    return '📐 **Transposition & Optical Formulas:**\n\n'
        '1. **Simple Transposition:** New Sphere = S + C, New Cyl = −C, New Axis = Axis ± 90°\n'
        '2. **Spherical Equivalent:** SE = S + C/2\n'
        '3. **Vertex Distance:** F₂ = F₁ / (1 − d·F₁)\n'
        '4. **Prentice\'s Rule:** Δ = c × F\n'
        '5. **Oblique Meridian:** Dt = Ds + Dc × sin²(θ)\n'
        '6. **Martin\'s Tilt Cylinder:** Fcyl = F × tan²(α)\n\n'
        'Ask me about any specific formula for a deeper explanation!';
  }

  String _smallTalkResponse(String input) {
    if (input.contains('thanks') || input.contains('thank you')) {
      return '😊 You\'re welcome, $_studentName! Remember — every question you ask makes you a better optometrist. Keep going!';
    }
    if (input.contains('great') || input.contains('awesome') || input.contains('good job')) {
      return '🙌 Thank you! Now let\'s keep that momentum going. Say "test me" when you\'re ready for your next challenge!';
    }
    return '😄 Happy to help! Shall we get back to some practice? Just say "test me" or ask me anything about transpositions!';
  }

  String _praiseFollowUp() {
    final praises = [
      '🌟 Want to try another question? Say "test me"!',
      '⚡ You\'re on a roll! Ready for a harder one? Say "test me hard"!',
      '🎯 Great accuracy! Your skills are building up. Check your progress in the Dashboard tab.',
    ];
    return praises[DateTime.now().second % praises.length];
  }

  String _unknownResponse(String userInput) {
    return '🤖 I\'m not sure I understood that. Here\'s what I can help with:\n\n'
        '• **Explanations:** "Explain transposition" / "What is toric?"\n'
        '• **Examples:** "Show me an example"\n'
        '• **Formulas:** "What\'s the formula for SE?"\n'
        '• **Testing:** "Test me" / "Quiz me"\n'
        '• **Hints:** "Give me a hint"\n'
        '• **Clinical:** "Why does this matter in clinic?"\n\n'
        'Try one of these! 😊';
  }

  String _getDailyTip() {
    if (_dailyTips.isEmpty) return _builtInTips[DateTime.now().dayOfYear % _builtInTips.length];
    return _dailyTips[DateTime.now().dayOfYear % _dailyTips.length];
  }

  String _extractTopic(String input) {
    // Remove common question words to isolate the topic
    return input
        .replaceAll(RegExp(r'(what is|what are|explain|tell me about|describe|show me|example of|how to calculate)\s*'), '')
        .trim();
  }

  String _followUp(String text) => '💬 $text';
  String _tip(String text) => '💡 $text';

  OptiBotMessage _msg(String text) => OptiBotMessage(
        text: text,
        isBot: true,
        timestamp: DateTime.now(),
      );

  // ── Built-in fallback knowledge ────────────────────────────────────────────

  static const Map<String, String> _builtInConcepts = {
    'transposition': 'Converting between plus and minus cylinder notation. Steps: (1) New sphere = S + C, (2) New cylinder = −C, (3) New axis = axis ± 90°.',
    'spherical equivalent': 'SE = Sphere + Cylinder/2. Represents overall lens power as a single sphere value. Axis is discarded.',
    'toric transposition': 'Surface tooling form used in lens manufacturing. Front spherical base curve (standard +6.00 D), back ocular base curve = sphere − front curve along axis, and cross curve = ocular base curve + cylinder at 90° away.',
    'vertex distance': 'Compensation for power change when lens position changes. F2 = F1 / (1 − d×F1)',
    'axis': 'Orientation of cylinder in degrees (1–180°). Rotates by 90° in transposition.',
    'cylinder': 'Corrects astigmatism. Power in one meridian only. Sign flips in transposition.',
    'prentice rule': 'Prentice\'s Rule: Δ = c × F (c in cm, F in diopters). Unintended decentration induces prism causing asthenopia or diplopia.',
    'pantoscopic tilt': 'Forward frame tilt (8°-12°). Tilted lenses induce cylinder parallel to tilt axis: Fcyl = F × tan²(α).',
    'wavefront': 'Higher-order optical aberrations mapped via Zernike polynomials (coma, spherical aberration) beyond spherocylindrical defocus.',
    'abbe value': 'Measures chromatic dispersion: ν = (nd - 1) / (nF - nC). High index materials with low Abbe cause transverse chromatic fringing.',
    'knapp law': 'For axial ametropia, spectacle lenses placed at the anterior focal point (15mm) keep retinal image size constant, avoiding aniseikonia.',
  };

  static const List<String> _builtInTips = [
    '💡 Remember the mnemonic: ADD, FLIP, ROTATE — the three steps of simple transposition!',
    '💡 Always check your axis is between 1° and 180° after transposition.',
    '💡 The spherical equivalent places the circle of least confusion on the retina.',
    '💡 Ophthalmologists write plus cylinder; optometrists use minus cylinder. Transposition bridges the two!',
    '💡 Practice makes permanent — not just perfect. Make sure you\'re practising correctly!',
    '💡 If your axis result is 0° or 180°, double-check — valid range is 1° to 180°.',
    '💡 A quick check: the optical power should be the same in both transposed forms. Use the optical cross to verify!',
  ];
}

extension _DateTimeExt on DateTime {
  int get dayOfYear {
    final startOfYear = DateTime(year, 1, 1);
    return difference(startOfYear).inDays;
  }
}
