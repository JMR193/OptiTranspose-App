import 'dart:math' as math;
import '../domain/entities/prescription.dart';
import '../domain/entities/quiz_question.dart';
import '../domain/entities/transposition_result.dart';
import '../core/constants/formula_constants.dart';

/// Generates clinically realistic random prescriptions and quiz questions
class PrescriptionGenerator {
  static final _rng = math.Random();

  /// Generate a random prescription within a difficulty band
  static Prescription generate({int band = 1}) {
    final bandConfig = ClinicalRanges.difficultyBands[band] ??
        ClinicalRanges.difficultyBands[1]!;

    final sphereAbs = bandConfig['sphereAbs']!;
    final cylMax = bandConfig['cylMax']!;
    final axisMultiple = bandConfig['axisMultiple']!.toInt();

    // Sphere: random within band, rounded to 0.25
    final sphereSteps = (sphereAbs * 2 / 0.25).round();
    final sphereRaw = (_rng.nextInt(sphereSteps + 1) * 0.25) - sphereAbs;
    final sphere = (sphereRaw * 4).round() / 4;

    // Cylinder: always non-zero, random sign, within band
    final cylSteps = (cylMax / 0.25).round();
    final cylMag = (_rng.nextInt(cylSteps) + 1) * 0.25;
    final cylinder = _rng.nextBool() ? cylMag : -cylMag;

    // Axis: integer between 1–180, constrained by axisMultiple
    final int axis;
    if (axisMultiple >= 90) {
      // Band 1: only 90 or 180
      axis = _rng.nextBool() ? 90 : 180;
    } else if (axisMultiple >= 45) {
      // Band 2: multiples of 45
      final choices = [45, 90, 135, 180];
      axis = choices[_rng.nextInt(choices.length)];
    } else if (axisMultiple >= 15) {
      // Band 3: multiples of 15
      axis = (_rng.nextInt(12) + 1) * 15;
    } else {
      // Band 4+: any axis 1–180
      axis = _rng.nextInt(180) + 1;
    }

    return Prescription(sphere: sphere, cylinder: cylinder, axis: axis);
  }

  /// Generate MCQ distractors for a simple transposition
  static List<Prescription> generateDistractors(Prescription correct) {
    final candidateDistractors = <Prescription>[
      // Distractor 1: Cylinder sign not flipped (E002)
      Prescription(
        sphere: correct.sphere,
        cylinder: -correct.cylinder,
        axis: correct.axis,
      ),
      // Distractor 2: Axis not rotated (kept original axis) (E003)
      Prescription(
        sphere: correct.sphere,
        cylinder: correct.cylinder,
        axis: correct.axis <= 90 ? correct.axis + 90 : correct.axis - 90,
      ),
      // Distractor 3: Sphere not updated (original sphere retained) (E001)
      Prescription(
        sphere: correct.sphere + correct.cylinder,
        cylinder: correct.cylinder,
        axis: correct.axis,
      ),
      // Distractor 4: Subtracted cylinder instead of adding
      Prescription(
        sphere: correct.sphere + (2 * correct.cylinder),
        cylinder: correct.cylinder,
        axis: correct.axis,
      ),
      // Distractor 5: Both sign and axis forgotten
      Prescription(
        sphere: correct.sphere,
        cylinder: -correct.cylinder,
        axis: correct.axis <= 90 ? correct.axis + 90 : correct.axis - 90,
      ),
      // Distractor 6: Oblique 45 degree rotation mistake
      Prescription(
        sphere: correct.sphere,
        cylinder: correct.cylinder,
        axis: ((correct.axis + 45 - 1) % 180) + 1,
      ),
    ];

    final uniqueDistractors = <Prescription>[];
    for (final cand in candidateDistractors) {
      if (cand != correct &&
          !uniqueDistractors.any((d) => d.formatted == cand.formatted)) {
        uniqueDistractors.add(cand);
      }
      if (uniqueDistractors.length >= 3) break;
    }

    // If candidate distractors did not produce 3 unique options (e.g. cylinder is 0.00 D)
    final fallbacks = [0.50, -0.50, 1.00, -1.00, 0.25, -0.25, 0.75, -0.75];
    int fbIdx = 0;
    while (uniqueDistractors.length < 3 && fbIdx < fallbacks.length) {
      final cand = Prescription(
        sphere: correct.sphere + fallbacks[fbIdx],
        cylinder: correct.cylinder.abs() < 0.12 ? -0.50 : correct.cylinder,
        axis: correct.axis <= 90 ? correct.axis + 90 : correct.axis - 90,
      );
      if (cand != correct &&
          !uniqueDistractors.any((d) => d.formatted == cand.formatted)) {
        uniqueDistractors.add(cand);
      }
      fbIdx++;
    }

    return uniqueDistractors;
  }

  /// Build a full MCQ quiz question
  static QuizQuestion buildMCQ({
    required Prescription original,
    required Prescription correct,
    int band = 1,
  }) {
    final distractors = generateDistractors(correct);
    final options = [correct, ...distractors]..shuffle(_rng);

    return QuizQuestion(
      id: 'q_${DateTime.now().millisecondsSinceEpoch}',
      prescription: original,
      correctAnswer: correct,
      transpositionType: TranspositionType.simple,
      mode: QuizMode.multipleChoice,
      difficulty: _bandToDifficulty(band),
      choices: options,
      steps: const [],
    );
  }

  /// Build a "Identify the Error" question
  static QuizQuestion buildIdentifyError({required int band}) {
    final original = generate(band: band);
    // Deliberately make a common mistake
    final errorType = _rng.nextInt(3);
    final Prescription wrongAnswer;
    final String errorDesc;

    switch (errorType) {
      case 0:
        // E002: Forgot to flip cylinder sign
        wrongAnswer = Prescription(
          sphere: original.sphere + original.cylinder,
          cylinder: original.cylinder, // should be -cylinder
          axis: original.axis <= 90 ? original.axis + 90 : original.axis - 90,
        );
        errorDesc = 'The cylinder sign was not flipped (kept original sign).';
        break;
      case 1:
        // E001: Wrong sphere (didn't add correctly)
        wrongAnswer = Prescription(
          sphere: original.sphere, // forgot to add cylinder
          cylinder: -original.cylinder,
          axis: original.axis <= 90 ? original.axis + 90 : original.axis - 90,
        );
        errorDesc = 'The sphere was not updated (cylinder was not added algebraically).';
        break;
      default:
        // E003: Axis not rotated (forgot 90 degree shift)
        wrongAnswer = Prescription(
          sphere: original.sphere + original.cylinder,
          cylinder: -original.cylinder,
          axis: original.axis, // intentionally unrotated
        );
        errorDesc = 'The axis was not rotated by 90°.';
    }

    return QuizQuestion(
      id: 'q_err_${DateTime.now().millisecondsSinceEpoch}',
      prescription: original,
      correctAnswer: Prescription(
        sphere: original.sphere + original.cylinder,
        cylinder: -original.cylinder,
        axis: original.axis <= 90 ? original.axis + 90 : original.axis - 90,
      ),
      transpositionType: TranspositionType.simple,
      mode: QuizMode.identifyError,
      difficulty: _bandToDifficulty(band),
      clinicalContext: 'Incorrect transposition given: ${wrongAnswer.formatted}',
      errorDescription: errorDesc,
      steps: const [],
    );
  }

  static QuizDifficulty _bandToDifficulty(int band) {
    if (band <= 2) return QuizDifficulty.easy;
    if (band <= 3) return QuizDifficulty.medium;
    return QuizDifficulty.hard;
  }

  /// Generate a gamified question for the 5-level Speed Challenge
  static OptiGameQuestion generateLevelQuestion(int level) {
    switch (level) {
      case 1:
        return _generateLevel1();
      case 2:
        return _generateLevel2();
      case 3:
        return _generateLevel3();
      case 4:
        return _generateLevel4();
      case 5:
        return _generateLevel5();
      default:
        return _generateLevel1();
    }
  }

  static OptiGameQuestion _generateLevel1() {
    final rx = generate(band: 1);
    final res = TranspositionCalculator.simple(rx);
    final correct = res.transposed!;
    final distractors = generateDistractors(correct);
    final options = [correct.formatted, ...distractors.take(3).map((d) => d.formatted)]..shuffle(_rng);

    return OptiGameQuestion(
      id: 'lvl1_${DateTime.now().microsecondsSinceEpoch}',
      level: 1,
      levelTitle: 'Novice Lensmeter',
      prompt: 'Transpose: ${rx.formatted}',
      subPrompt: rx.isPlusCylinder ? 'Convert to minus-cylinder form' : 'Convert to plus-cylinder form',
      correctAnswer: correct.formatted,
      options: options,
      stepByStepExplanation:
          '1. New Sphere: (${rx.sphere >= 0 ? "+${rx.sphere.toStringAsFixed(2)}" : rx.sphere.toStringAsFixed(2)}) + (${rx.cylinder >= 0 ? "+${rx.cylinder.toStringAsFixed(2)}" : rx.cylinder.toStringAsFixed(2)}) = ${correct.sphere >= 0 ? "+${correct.sphere.toStringAsFixed(2)}" : correct.sphere.toStringAsFixed(2)} D\n'
          '2. New Cylinder: Invert sign of ${rx.cylinder >= 0 ? "+${rx.cylinder.toStringAsFixed(2)}" : rx.cylinder.toStringAsFixed(2)} → ${correct.cylinder >= 0 ? "+${correct.cylinder.toStringAsFixed(2)}" : correct.cylinder.toStringAsFixed(2)} D\n'
          '3. New Axis: ${rx.axis}° ${rx.axis <= 90 ? "+ 90°" : "- 90°"} = ${correct.axis}°',
      clinicalPearl:
          'Optical laboratories require minus-cylinder notation so toric curves can be surfaced on the concave ocular back surface, keeping the front convex surface spherical for optimal aesthetics and minimal aberrations.',
      referenceRx: rx,
    );
  }

  static OptiGameQuestion _generateLevel2() {
    final isClassification = _rng.nextBool();
    if (isClassification) {
      final choices = ['With-the-Rule (WTR)', 'Against-the-Rule (ATR)', 'Oblique Astigmatism'];
      final typeChoice = _rng.nextInt(3);
      final double cyl = -((_rng.nextInt(6) + 2) * 0.25);
      final double sph = ((_rng.nextInt(8) - 4) * 0.50);
      final int axis;
      final String correct;
      final String explanation;

      if (typeChoice == 0) {
        // WTR: minus cyl axis near 180 (150-180 or 1-30)
        axis = _rng.nextBool() ? 165 + _rng.nextInt(15) : 1 + _rng.nextInt(20);
        correct = 'With-the-Rule (WTR)';
        explanation = 'With-the-rule astigmatism has the steepest corneal meridian near 90° (vertical), meaning the correcting minus cylinder axis lies near 180° (within ±30° of 180°).';
      } else if (typeChoice == 1) {
        // ATR: minus cyl axis near 90 (60-120)
        axis = 75 + _rng.nextInt(30);
        correct = 'Against-the-Rule (ATR)';
        explanation = 'Against-the-rule astigmatism has the steepest corneal meridian near 180° (horizontal), meaning the correcting minus cylinder axis lies near 90° (within ±30° of 90°). Common in elderly patients.';
      } else {
        // Oblique: 31-59 or 121-149
        axis = _rng.nextBool() ? 35 + _rng.nextInt(20) : 125 + _rng.nextInt(20);
        correct = 'Oblique Astigmatism';
        explanation = 'Oblique astigmatism occurs when the principal meridians lie significantly away from the horizontal and vertical axes (between 31°–59° and 121°–149°).';
      }

      final rx = Prescription(sphere: sph, cylinder: cyl, axis: axis);
      final options = List<String>.from(choices)..add('Lenticular Irregular')..shuffle(_rng);

      return OptiGameQuestion(
        id: 'lvl2_${DateTime.now().microsecondsSinceEpoch}',
        level: 2,
        levelTitle: 'Corneal Topographer',
        prompt: 'Classify this astigmatism: ${rx.formatted}',
        subPrompt: 'Identify the clinical orientation based on cylinder axis',
        correctAnswer: correct,
        options: options.take(4).toList(),
        stepByStepExplanation: explanation,
        clinicalPearl:
          'Children and young adults typically present with With-the-Rule astigmatism due to eyelid tension. With age, the cornea flattens vertically, causing a physiologic shift toward Against-the-Rule astigmatism.',
        referenceRx: rx,
      );
    } else {
      // Oblique axis transposition
      final rx = generate(band: 3);
      final res = TranspositionCalculator.simple(rx);
      final correct = res.transposed!;
      final distractors = generateDistractors(correct);
      final options = [correct.formatted, ...distractors.take(3).map((d) => d.formatted)]..shuffle(_rng);

      return OptiGameQuestion(
        id: 'lvl2_tr_${DateTime.now().microsecondsSinceEpoch}',
        level: 2,
        levelTitle: 'Corneal Topographer',
        prompt: 'Transpose with oblique axis: ${rx.formatted}',
        subPrompt: 'Calculate the exact 90° perpendicular meridian',
        correctAnswer: correct.formatted,
        options: options,
        stepByStepExplanation:
            '1. New Sphere: ${rx.sphere.toStringAsFixed(2)} + ${rx.cylinder.toStringAsFixed(2)} = ${correct.sphere.toStringAsFixed(2)} D\n'
            '2. New Cylinder: Sign flipped to ${correct.cylinder >= 0 ? "+" : ""}${correct.cylinder.toStringAsFixed(2)} D\n'
            '3. Oblique Axis: ${rx.axis}° ${rx.axis <= 90 ? "+ 90°" : "- 90°"} = ${correct.axis}°',
        clinicalPearl:
            'Oblique cylinders require strict tolerance verification because oblique optical distortion creates torsional image magnification, frequently causing patients to report tilted floors or walls.',
        referenceRx: rx,
      );
    }
  }

  static OptiGameQuestion _generateLevel3() {
    final isSE = _rng.nextBool();
    if (isSE) {
      final double sph = ((_rng.nextInt(12) - 6) * 0.50);
      final double cyl = -((_rng.nextInt(8) + 1) * 0.50); // e.g. -0.50 to -4.00
      final int axis = (_rng.nextInt(18) + 1) * 10;
      final rx = Prescription(sphere: sph, cylinder: cyl, axis: axis);
      final double se = sph + (cyl / 2.0);
      final String correct = '${se >= 0 ? "+" : ""}${se.toStringAsFixed(2)} D';

      final d1 = '${(sph + cyl) >= 0 ? "+" : ""}${(sph + cyl).toStringAsFixed(2)} D'; // forgot half
      final d2 = '${(sph - (cyl / 2.0)) >= 0 ? "+" : ""}${(sph - (cyl / 2.0)).toStringAsFixed(2)} D'; // subtracted
      final d3 = '${sph >= 0 ? "+" : ""}${sph.toStringAsFixed(2)} D'; // sphere alone

      final set = <String>{correct, d1, d2, d3};
      while (set.length < 4) {
        final randSe = se + ((_rng.nextInt(5) - 2) * 0.50);
        set.add('${randSe >= 0 ? "+" : ""}${randSe.toStringAsFixed(2)} D');
      }
      final options = set.toList()..shuffle(_rng);

      return OptiGameQuestion(
        id: 'lvl3_se_${DateTime.now().microsecondsSinceEpoch}',
        level: 3,
        levelTitle: 'Toric Surfacing Master',
        prompt: 'Calculate Spherical Equivalent (SE): ${rx.formatted}',
        subPrompt: 'Formula: SE = Sphere + (Cylinder ÷ 2)',
        correctAnswer: correct,
        options: options,
        stepByStepExplanation:
            '1. Cylinder ÷ 2 = ${cyl.toStringAsFixed(2)} ÷ 2 = ${(cyl / 2).toStringAsFixed(2)} D\n'
            '2. Sphere + (Cyl / 2) = ${sph.toStringAsFixed(2)} + (${(cyl / 2).toStringAsFixed(2)}) = $correct\n'
            '3. Axis is completely discarded because spherical equivalent is an omnidirectional spherical power.',
        clinicalPearl:
            'The Spherical Equivalent positions the Circle of Least Confusion (CLC) in the Interval of Sturm directly on the photoreceptor layer of the retina, yielding optimal visual acuity when astigmatism cannot be corrected.',
        referenceRx: rx,
      );
    } else {
      // Toric surfacing Base Curve and Cross Curve
      const double baseCurveFront = 6.00;
      final double sph = -((_rng.nextInt(8) + 2) * 0.50); // e.g. -1.00 to -5.00
      final double cyl = -((_rng.nextInt(4) + 1) * 0.50); // e.g. -0.50 to -2.00
      final rx = Prescription(sphere: sph, cylinder: cyl, axis: 90);
      final double backBaseCurve = sph - baseCurveFront; // e.g. -2.00 - 6.00 = -8.00
      final double backCrossCurve = backBaseCurve + cyl; // e.g. -8.00 + (-1.00) = -9.00

      final correct = '${backBaseCurve.toStringAsFixed(2)} / ${backCrossCurve.toStringAsFixed(2)} D';
      final d1 = '${(backBaseCurve + 1.0).toStringAsFixed(2)} / ${(backCrossCurve + 1.0).toStringAsFixed(2)} D';
      final d2 = '${backBaseCurve.toStringAsFixed(2)} / ${(backBaseCurve - cyl).toStringAsFixed(2)} D';
      final d3 = '${(-backBaseCurve).toStringAsFixed(2)} / ${(-backCrossCurve).toStringAsFixed(2)} D';

      final optionsSet = <String>{correct, d1, d2, d3};
      int tcIdx = 1;
      while (optionsSet.length < 4) {
        optionsSet.add('${(backBaseCurve - tcIdx).toStringAsFixed(2)} / ${(backCrossCurve - tcIdx).toStringAsFixed(2)} D');
        tcIdx++;
      }
      final options = optionsSet.toList()..shuffle(_rng);

      return OptiGameQuestion(
        id: 'lvl3_tc_${DateTime.now().microsecondsSinceEpoch}',
        level: 3,
        levelTitle: 'Toric Surfacing Master',
        prompt: 'Surfacing Toric Back Curves: ${rx.formatted}',
        subPrompt: 'With front spherical Base Curve +6.00 D, calculate (Base / Cross) ocular curves',
        correctAnswer: correct,
        options: options,
        stepByStepExplanation:
            '1. Ocular Base Curve = Total Sphere Power - Front Curve = ${sph.toStringAsFixed(2)} - (+6.00) = ${backBaseCurve.toStringAsFixed(2)} D\n'
            '2. Ocular Cross Curve = Ocular Base Curve + Cylinder = ${backBaseCurve.toStringAsFixed(2)} + (${cyl.toStringAsFixed(2)}) = ${backCrossCurve.toStringAsFixed(2)} D\n'
            'Resulting tool specification: +6.00 D Front / ${backBaseCurve.toStringAsFixed(2)} D & ${backCrossCurve.toStringAsFixed(2)} D Back.',
        clinicalPearl:
            'The cross curve is always ground at 90° to the base curve. Minus-cylinder back toric surfacing minimizes distortion when the patient gazes obliquely away from the optical center.',
        referenceRx: rx,
      );
    }
  }

  static OptiGameQuestion _generateLevel4() {
    // Vertex Distance / BVD compensation
    final isMyope = _rng.nextBool();
    final double specPower;
    final int bvdMm = 12 + _rng.nextInt(3); // 12, 13, 14 mm
    final double bvdMeters = bvdMm / 1000.0;

    if (isMyope) {
      specPower = -((_rng.nextInt(7) + 6) * 0.50); // -6.00 to -9.00
    } else {
      specPower = ((_rng.nextInt(6) + 6) * 0.50); // +6.00 to +9.00
    }

    final double contactPowerRaw = specPower / (1.0 - (bvdMeters * specPower));
    final double contactPower = (contactPowerRaw * 4).round() / 4.0; // round to 0.25D

    final correct = '${contactPower >= 0 ? "+" : ""}${contactPower.toStringAsFixed(2)} D';
    final uncompensated = '${specPower >= 0 ? "+" : ""}${specPower.toStringAsFixed(2)} D';
    final overShift = '${(contactPower + (isMyope ? -0.75 : 0.75)) >= 0 ? "+" : ""}${(contactPower + (isMyope ? -0.75 : 0.75)).toStringAsFixed(2)} D';
    final invertedShift = '${(contactPower + (isMyope ? 1.0 : -1.0)) >= 0 ? "+" : ""}${(contactPower + (isMyope ? 1.0 : -1.0)).toStringAsFixed(2)} D';

    final optionsSet = <String>{correct, uncompensated, overShift, invertedShift};
    final fallbacks = [0.50, -0.50, 0.75, -0.75, 1.00, -1.00, 1.25, -1.25];
    int fbIdx = 0;
    while (optionsSet.length < 4 && fbIdx < fallbacks.length) {
      final r = contactPower + fallbacks[fbIdx];
      optionsSet.add('${r >= 0 ? "+" : ""}${r.toStringAsFixed(2)} D');
      fbIdx++;
    }
    final options = optionsSet.toList()..shuffle(_rng);

    return OptiGameQuestion(
      id: 'lvl4_bvd_${DateTime.now().microsecondsSinceEpoch}',
      level: 4,
      levelTitle: 'Refractive Specialist',
      prompt: 'Convert spectacle Rx ${specPower >= 0 ? "+" : ""}${specPower.toStringAsFixed(2)} DS at ${bvdMm}mm BVD to Contact Lens power',
      subPrompt: 'Formula: F_cl = F_spec ÷ (1 - d × F_spec)',
      correctAnswer: correct,
      options: options,
      stepByStepExplanation:
          '1. d = ${bvdMm}mm = ${bvdMeters.toStringAsFixed(3)} m\n'
          '2. Denominator: 1 - (${bvdMeters.toStringAsFixed(3)} × ${specPower.toStringAsFixed(2)}) = ${(1.0 - (bvdMeters * specPower)).toStringAsFixed(3)}\n'
          '3. F_cl = ${specPower.toStringAsFixed(2)} ÷ ${(1.0 - (bvdMeters * specPower)).toStringAsFixed(3)} = ${contactPowerRaw.toStringAsFixed(2)} D → Rounded to standard step: $correct',
      clinicalPearl:
          isMyope
              ? 'When a minus lens moves closer to the eye, it increases effective minus power. Hence, the contact lens prescription requires LESS minus than the glasses!'
              : 'When a plus lens moves closer to the eye, it loses effective plus power. Hence, the contact lens prescription requires MORE plus than the glasses!',
    );
  }

  static OptiGameQuestion _generateLevel5() {
    // Prentice's Rule: Delta = c * F
    final isOD = _rng.nextBool();
    final eyeStr = isOD ? 'Right Eye (OD)' : 'Left Eye (OS)';
    final isPlus = _rng.nextBool();
    final double power = isPlus ? ((_rng.nextInt(5) + 3) * 1.0) : -((_rng.nextInt(5) + 3) * 1.0); // 3 to 7 D
    final int decMm = _rng.nextInt(5) + 3; // 3 to 7 mm
    final double decCm = decMm / 10.0;
    final double prismDelta = decCm * power.abs();

    final isTemporal = _rng.nextBool();
    final String decDirection = isTemporal ? 'temporally (outward)' : 'nasally (inward)';

    // Base determination:
    // Plus lens = base toward decentration
    // Minus lens = base opposite decentration
    final String base;
    if (isPlus) {
      base = isTemporal ? 'Base Out (BO)' : 'Base In (BI)';
    } else {
      base = isTemporal ? 'Base In (BI)' : 'Base Out (BO)';
    }

    final correct = '${prismDelta.toStringAsFixed(2)}Δ $base';
    final oppositeBase = '${prismDelta.toStringAsFixed(2)}Δ ${base.contains("BO") ? "Base In (BI)" : "Base Out (BO)"}';
    final mmError = '${(prismDelta * 10).toStringAsFixed(1)}Δ $base';
    final halfError = '${(prismDelta / 2).toStringAsFixed(2)}Δ $base';

    final optionsSet = <String>{correct, oppositeBase, mmError, halfError};
    int extraCounter = 1;
    while (optionsSet.length < 4) {
      optionsSet.add('${(prismDelta + extraCounter * 0.75).toStringAsFixed(2)}Δ $base');
      extraCounter++;
    }
    final options = optionsSet.toList()..shuffle(_rng);

    return OptiGameQuestion(
      id: 'lvl5_pr_${DateTime.now().microsecondsSinceEpoch}',
      level: 5,
      levelTitle: 'Master Professor of Optics',
      prompt: 'A ${power >= 0 ? "+" : ""}${power.toStringAsFixed(2)} D lens in $eyeStr is decentred ${decMm}mm $decDirection. Find induced prism.',
      subPrompt: 'Prentice\'s Rule: Δ = c × F (where c is in centimeters)',
      correctAnswer: correct,
      options: options,
      stepByStepExplanation:
          '1. Convert decentration to centimeters: c = ${decMm}mm = ${decCm.toStringAsFixed(1)} cm\n'
          '2. Calculate prism magnitude: Δ = ${decCm.toStringAsFixed(1)} cm × ${power.abs().toStringAsFixed(2)} D = ${prismDelta.toStringAsFixed(2)}Δ\n'
          '3. Determine Base Direction: For a ${isPlus ? "plus (convex) lens behaving base-to-base" : "minus (concave) lens behaving apex-to-apex"}, decentering $decDirection shifts the optical base to $base.',
      clinicalPearl:
          'Unintended prismatic decentration in spectacles causes visual fatigue, asthenopia, and vertical diplopia. ANSI Z80.1 requires horizontal prism tolerance within ±0.67Δ and vertical prism within ±0.33Δ.',
    );
  }
}

/// Rich gamified question model for Speed Challenge and Game Levels
class OptiGameQuestion {
  final String id;
  final int level;
  final String levelTitle;
  final String prompt;
  final String subPrompt;
  final String correctAnswer;
  final List<String> options;
  final String stepByStepExplanation;
  final String clinicalPearl;
  final Prescription? referenceRx;

  const OptiGameQuestion({
    required this.id,
    required this.level,
    required this.levelTitle,
    required this.prompt,
    required this.subPrompt,
    required this.correctAnswer,
    required this.options,
    required this.stepByStepExplanation,
    required this.clinicalPearl,
    this.referenceRx,
  });
}
