import 'package:flutter_test/flutter_test.dart';
import 'package:optitranspose/domain/entities/prescription.dart';
import 'package:optitranspose/domain/entities/transposition_result.dart';
import 'package:optitranspose/domain/entities/astigmatism_analysis.dart';
import 'package:optitranspose/domain/entities/prentice_result.dart';
import 'package:optitranspose/domain/entities/ansi_tolerance.dart';
import 'package:optitranspose/domain/entities/visual_acuity.dart';
import 'package:optitranspose/domain/entities/accommodation_result.dart';
import 'package:optitranspose/domain/entities/aca_ratio_result.dart';
import 'package:optitranspose/domain/entities/cct_iop_result.dart';
import 'package:optitranspose/domain/entities/keratometry_result.dart';
import 'package:optitranspose/core/utils/number_parser.dart';
import 'package:optitranspose/services/prescription_generator.dart';
import 'package:optitranspose/services/widget_data_service.dart';

void main() {
  group('OptiTranspose Calculations & Physics Test Suite', () {
    test('Simple Transposition: Minus cyl to Plus cyl with axis <= 90', () {
      const rx = Prescription(sphere: 2.00, cylinder: -1.50, axis: 75);
      final result = TranspositionCalculator.simple(rx);

      expect(result.transposed, isNotNull);
      expect(result.transposed!.sphere, 0.50);
      expect(result.transposed!.cylinder, 1.50);
      expect(result.transposed!.axis, 165);
    });

    test('Simple Transposition: Plus cyl to Minus cyl with axis > 90', () {
      const rx = Prescription(sphere: 1.00, cylinder: 2.00, axis: 135);
      final result = TranspositionCalculator.simple(rx);

      expect(result.transposed, isNotNull);
      expect(result.transposed!.sphere, 3.00);
      expect(result.transposed!.cylinder, -2.00);
      expect(result.transposed!.axis, 45);
    });

    test('Spherical Equivalent calculation: Myopic astigmatism', () {
      const rx = Prescription(sphere: -3.00, cylinder: -2.00, axis: 180);
      final result = TranspositionCalculator.sphericalEquivalent(rx);

      expect(result.scalarResult, -4.00);
    });

    test('Spherical Equivalent calculation: Hyperopic astigmatism', () {
      const rx = Prescription(sphere: 2.50, cylinder: 1.50, axis: 90);
      final result = TranspositionCalculator.sphericalEquivalent(rx);

      expect(result.scalarResult, 3.25);
    });

    test('Vertex Distance conversion: High myope spectacle to contact lens', () {
      // -10.00 DS at 12mm vertex: F_cl = -10 / (1 - 0.012 * (-10)) = -10 / 1.12 = -8.93 -> rounds to -9.00
      const rx = Prescription(sphere: -10.00, cylinder: 0.00, axis: 180);
      final result = TranspositionCalculator.vertexDistance(rx, 12.0);

      expect(result.transposed, isNotNull);
      expect(result.transposed!.sphere, -9.00);
    });

    test('Toric Transposition: Base Curve and Cross Curve extraction', () {
      // +2.00 / +1.00 x 90 -> Minus cyl form: +3.00 / -1.00 x 180
      const rx = Prescription(sphere: 2.00, cylinder: 1.00, axis: 90);
      final result = TranspositionCalculator.toric(rx);

      expect(result.transposed, isNotNull);
      expect(result.transposed!.sphere, 3.00);
      expect(result.transposed!.cylinder, -1.00);
      expect(result.transposed!.axis, 180);
      expect(result.steps.length, 4);
    });

    test('Prescription formatting and signs', () {
      const rx = Prescription(sphere: 2.50, cylinder: -1.25, axis: 90);
      expect(rx.formatted, '+2.50 / -1.25 × 90°');
      expect(rx.isPlusCylinder, isFalse);

      const plusRx = Prescription(sphere: -1.00, cylinder: 0.75, axis: 45);
      expect(plusRx.formatted, '-1.00 / +0.75 × 45°');
      expect(plusRx.isPlusCylinder, isTrue);
    });
  });

  group('Astigmatism Analysis & Conoid of Sturm Tests', () {
    test('Compound Myopic Astigmatism with Rule', () {
      final analysis = AstigmatismAnalysis.analyze(
        const Prescription(sphere: -2.00, cylinder: -1.50, axis: 180),
      );
      expect(analysis.type, AstigmatismType.compoundMyopic);
      expect(analysis.axisType, AstigmaticAxisType.withTheRule);
      expect(analysis.meridian1Power, -2.00); // at axis 180
      expect(analysis.meridian2Power, -3.50); // at axis 90
      expect(analysis.intervalOfSturmDiopters, closeTo(1.50, 0.01));
      expect(analysis.circleOfLeastConfusion, -2.75);
    });

    test('Mixed Astigmatism Against the Rule', () {
      final analysis = AstigmatismAnalysis.analyze(
        const Prescription(sphere: 2.00, cylinder: -3.00, axis: 90),
      );
      expect(analysis.type, AstigmatismType.mixed);
      expect(analysis.axisType, AstigmaticAxisType.againstTheRule);
      expect(analysis.meridian1Power, 2.00);
      expect(analysis.meridian2Power, -1.00);
      expect(analysis.circleOfLeastConfusion, 0.50);
    });

    test("Euler's Formula Meridian Probe calculation", () {
      // Rx: +2.00 / +2.00 x 90
      // At theta = 90 (axis): sin(0) = 0 -> Power = +2.00
      // At theta = 180 (perp): sin(90) = 1 -> Power = +4.00
      // At theta = 135 (45 deg diff): sin^2(45) = 0.5 -> Power = +2.00 + 2.00 * 0.5 = +3.00
      const testRx = Prescription(sphere: 2.00, cylinder: 2.00, axis: 90);
      final powerAt90 = AstigmatismAnalysis.calculatePowerAtMeridian(
        rx: testRx,
        angleDegrees: 90,
      );
      expect(powerAt90, closeTo(2.00, 0.001));

      final powerAt180 = AstigmatismAnalysis.calculatePowerAtMeridian(
        rx: testRx,
        angleDegrees: 180,
      );
      expect(powerAt180, closeTo(4.00, 0.001));

      final powerAt135 = AstigmatismAnalysis.calculatePowerAtMeridian(
        rx: testRx,
        angleDegrees: 135,
      );
      expect(powerAt135, closeTo(3.00, 0.001));
    });
  });

  group("Prentice's Rule Calculations & Vector Tests", () {
    test('Minus lens decentered out gives Base In prism', () {
      // Right eye: -4.00 DS decentered 5mm Out (temporal)
      // For minus lens: moving optical center temporally displaces image nasally -> Base In (BI)
      // Delta = c * F = 0.5 cm * 4.00 D = 2.00 prism diopters
      const minusRx = Prescription(sphere: -4.00, cylinder: 0.00, axis: 180);
      final result = PrenticeResult.calculate(
        prescription: minusRx,
        horizontalDecentrationMm: 5.0,
        verticalDecentrationMm: 0.0,
        isRightEye: true,
      );

      expect(result.horizontalPrismDelta, closeTo(2.00, 0.01));
      expect(result.horizontalBase, HorizontalBase.inBase);
      expect(result.resultantPrismDelta, closeTo(2.00, 0.01));
      expect(result.meetsAnsiHorizontal, isFalse); // > 0.67 Δ
    });

    test('Plus lens decentered up gives Base Up prism', () {
      // Right eye: +3.00 DS decentered 2mm Up
      // Delta = 0.2 cm * 3.00 D = 0.60 prism diopters
      const plusRx = Prescription(sphere: 3.00, cylinder: 0.00, axis: 90);
      final result = PrenticeResult.calculate(
        prescription: plusRx,
        horizontalDecentrationMm: 0.0,
        verticalDecentrationMm: 2.0,
        isRightEye: true,
      );

      expect(result.verticalPrismDelta, closeTo(0.60, 0.01));
      expect(result.verticalBase, VerticalBase.upBase);
      expect(result.meetsAnsiVertical, isFalse); // > 0.33 Δ vertical tolerance
    });
  });

  group('ANSI Z80.1 Lab Tolerance Checker Tests', () {
    test('Perfect match yields 100% pass', () {
      final report = AnsiToleranceReport.evaluate(
        ordered: const Prescription(sphere: -2.00, cylinder: -1.00, axis: 90),
        measured: const Prescription(sphere: -2.00, cylinder: -1.00, axis: 90),
      );

      expect(report.overallPass, isTrue);
      expect(report.items.length, 3);
      expect(report.items.every((r) => r.isPass), isTrue);
    });

    test('Sphere error exceeding 0.13 D fails ANSI tolerance', () {
      final report = AnsiToleranceReport.evaluate(
        ordered: const Prescription(sphere: -2.00, cylinder: -1.00, axis: 90),
        measured: const Prescription(sphere: -2.25, cylinder: -1.00, axis: 90),
      );

      expect(report.overallPass, isFalse);
      final sphereCheck = report.items.firstWhere((r) => r.parameter == 'Sphere Power');
      expect(sphereCheck.isPass, isFalse);
    });

    test('Axis error for cyl <= 0.50 D allows up to ±7°', () {
      final reportPass = AnsiToleranceReport.evaluate(
        ordered: const Prescription(sphere: 1.00, cylinder: 0.50, axis: 90),
        measured: const Prescription(sphere: 1.00, cylinder: 0.50, axis: 96),
      );
      expect(reportPass.overallPass, isTrue);

      final reportFail = AnsiToleranceReport.evaluate(
        ordered: const Prescription(sphere: 1.00, cylinder: 0.50, axis: 90),
        measured: const Prescription(sphere: 1.00, cylinder: 0.50, axis: 98),
      );
      expect(reportFail.overallPass, isFalse);
    });

    test('Axis tolerance for cyl <= 0.25 D allows up to ±14°', () {
      final reportPass = AnsiToleranceReport.evaluate(
        ordered: const Prescription(sphere: 2.00, cylinder: -0.25, axis: 90),
        measured: const Prescription(sphere: 2.00, cylinder: -0.25, axis: 104),
      );
      expect(reportPass.overallPass, isTrue);

      final reportFail = AnsiToleranceReport.evaluate(
        ordered: const Prescription(sphere: 2.00, cylinder: -0.25, axis: 90),
        measured: const Prescription(sphere: 2.00, cylinder: -0.25, axis: 106),
      );
      expect(reportFail.overallPass, isFalse);
    });
  });

  group('Advanced Upgrades & Spherocylindrical Vertex Tests', () {
    test('Toric transposition preserves minus-cylinder notation', () {
      const minusRx = Prescription(sphere: 3.00, cylinder: -1.00, axis: 180);
      final result = TranspositionCalculator.toric(minusRx);
      expect(result.transposed, isNotNull);
      expect(result.transposed!.sphere, 3.00);
      expect(result.transposed!.cylinder, -1.00);
      expect(result.transposed!.axis, 180);
    });

    test('Vertex Distance independently compensates both principal meridians', () {
      // Spectacle: -8.00 / -4.00 x 90 at 12mm
      // Meridian 1 (at 180 deg): -8.00 D -> -8 / (1 - 0.012 * (-8)) = -7.30 D -> -7.25 D
      // Meridian 2 (at 90 deg): -12.00 D -> -12 / (1 - 0.012 * (-12)) = -10.49 D -> -10.50 D
      // Resulting cyl = F2 - F1 = -10.50 - (-7.25) = -3.25 D at axis 90
      const astigmaticRx = Prescription(sphere: -8.00, cylinder: -4.00, axis: 90);
      final result = TranspositionCalculator.vertexDistance(astigmaticRx, 12.0);

      expect(result.transposed, isNotNull);
      expect(result.transposed!.sphere, -7.25);
      expect(result.transposed!.cylinder, -3.25);
      expect(result.transposed!.axis, 90);
    });

    test('Speed Challenge 5-Level Question Generator generates valid questions', () {
      for (int lvl = 1; lvl <= 5; lvl++) {
        final q = PrescriptionGenerator.generateLevelQuestion(lvl);
        expect(q.level, lvl);
        expect(q.options.length, 4);
        expect(q.options.contains(q.correctAnswer), isTrue);
        expect(q.prompt.isNotEmpty, isTrue);
        expect(q.stepByStepExplanation.isNotEmpty, isTrue);
        expect(q.clinicalPearl.isNotEmpty, isTrue);
      }
    });

    test('Historical Case 11: 1950s Aphakic Spectacle Transposition', () {
      // +11.50 / +1.50 x 90 -> +13.00 / -1.50 x 180
      const aphakicRx = Prescription(sphere: 11.50, cylinder: 1.50, axis: 90);
      final res = TranspositionCalculator.simple(aphakicRx);
      expect(res.transposed!.sphere, 13.00);
      expect(res.transposed!.cylinder, -1.50);
      expect(res.transposed!.axis, 180);
    });

    test('Futuristic Case 14: Wavefront-guided Refraction Transposition', () {
      // +1.25 / -2.50 x 165 -> -1.25 / +2.50 x 75
      const wavefrontRx = Prescription(sphere: 1.25, cylinder: -2.50, axis: 165);
      final res = TranspositionCalculator.simple(wavefrontRx);
      expect(res.transposed!.sphere, -1.25);
      expect(res.transposed!.cylinder, 2.50);
      expect(res.transposed!.axis, 75);
    });
  });

  group('OptiNumberParser & Edge Case Hardening Tests', () {
    test('OptiNumberParser handles European commas, unicode minus signs, and degrees', () {
      expect(OptiNumberParser.tryParseDouble('+2,50'), 2.50);
      expect(OptiNumberParser.tryParseDouble('−3.25'), -3.25); // U+2212 Minus
      expect(OptiNumberParser.tryParseDouble('–1,75'), -1.75); // U+2013 En Dash
      expect(OptiNumberParser.tryParseInt('90°'), 90);
      expect(OptiNumberParser.tryParseInt(' 180 '), 180);
      expect(OptiNumberParser.tryParseInt(''), isNull);
      expect(OptiNumberParser.tryParseInt('abc'), isNull);
    });

    test('OptiNumberParser axis normalization and circular difference', () {
      expect(OptiNumberParser.normalizeAxis(0), 180);
      expect(OptiNumberParser.normalizeAxis(180), 180);
      expect(OptiNumberParser.normalizeAxis(360), 180);
      expect(OptiNumberParser.normalizeAxis(1), 1);
      expect(OptiNumberParser.normalizeAxis(185), 5);

      // Shortest circular difference (0 to 90 degrees)
      expect(OptiNumberParser.axisDifference(1, 180), 1);
      expect(OptiNumberParser.axisDifference(0, 180), 0);
      expect(OptiNumberParser.axisDifference(5, 175), 10);
      expect(OptiNumberParser.axisDifference(90, 180), 90);
      expect(OptiNumberParser.axisDifference(45, 135), 90);

      // isAxisMatch validation
      expect(OptiNumberParser.isAxisMatch(180, 180, cylPower: -1.0), isTrue);
      expect(OptiNumberParser.isAxisMatch(0, 180, cylPower: -1.0), isTrue);
      expect(OptiNumberParser.isAxisMatch(1, 180, cylPower: -1.0, toleranceDeg: 1), isTrue);
      expect(OptiNumberParser.isAxisMatch(null, 180, cylPower: -1.0), isFalse);
      // Spherical lens (cyl < 0.12): axis clinically arbitrary, passes even if null
      expect(OptiNumberParser.isAxisMatch(null, 180, cylPower: 0.0), isTrue);
    });

    test('PrescriptionGenerator produces 3 unique distractors even for 0.00 D cylinder', () {
      const sphRx = Prescription(sphere: 2.00, cylinder: 0.00, axis: 90);
      final distractors = PrescriptionGenerator.generateDistractors(sphRx);
      expect(distractors.length, greaterThanOrEqualTo(3));
      final formats = distractors.map((d) => d.formatted).toSet();
      expect(formats.length, distractors.length); // All unique
      expect(formats.contains(sphRx.formatted), isFalse); // None matches correct answer
    });

    test('Question generators always output 4 unique options across iterations', () {
      for (int i = 0; i < 25; i++) {
        final q3 = PrescriptionGenerator.generateLevelQuestion(3);
        expect(q3.options.toSet().length, 4, reason: 'Level 3 options must be unique');

        final q4 = PrescriptionGenerator.generateLevelQuestion(4);
        expect(q4.options.toSet().length, 4, reason: 'Level 4 options must be unique');

        final q5 = PrescriptionGenerator.generateLevelQuestion(5);
        expect(q5.options.toSet().length, 4, reason: 'Level 5 options must be unique');
      }
    });

    test('Vertex distance singularity guard prevents division by zero or NaN', () {
      // 1 - d * F = 0 when d = 20mm (0.02m) and F = +50.00 D
      const highPlus = Prescription(sphere: 50.00, cylinder: 0.00, axis: 90);
      final res = TranspositionCalculator.vertexDistance(highPlus, 20.0);
      expect(res.transposed, isNotNull);
      expect(res.transposed!.sphere.isFinite, isTrue);
    });

    test('ANSI Z80.1 evaluation handles spherical lenses without axis failure', () {
      const ordSph = Prescription(sphere: -3.00, cylinder: 0.00, axis: 180);
      const measSph = Prescription(sphere: -3.05, cylinder: 0.00, axis: 45);
      final report = AnsiToleranceReport.evaluate(ordered: ordSph, measured: measSph);
      expect(report.overallPass, isTrue);
    });
  });

  group('OcuLearning Clinical Tools & Nomograms Test Suite', () {
    test('VisualAcuity Snellen to logMAR and ETDRS conversions', () {
      // 20/20 standard
      final va2020 = VisualAcuity.fromSnellenFtDenominator(20);
      expect(va2020.decimal, closeTo(1.0, 0.001));
      expect(va2020.logMar, closeTo(0.00, 0.01));
      expect(va2020.etdrsLetters, 85);
      expect(va2020.snellenM, '6/6');

      // 20/200 legal blindness threshold
      final va20200 = VisualAcuity.fromSnellenFtDenominator(200);
      expect(va20200.decimal, closeTo(0.1, 0.001));
      expect(va20200.logMar, closeTo(1.00, 0.01));
      expect(va20200.etdrsLetters, 35);
      expect(va20200.snellenM, '6/60');

      // Low vision conversion: Counting Fingers
      final vaCf = VisualAcuity.cf();
      expect(vaCf.logMar, 1.98);
      expect(vaCf.etdrsLetters, 0);

      // Low vision conversion: Hand Motion
      final vaHm = VisualAcuity.hm();
      expect(vaHm.logMar, 2.28);

      // Low vision conversion: Light Perception
      final vaLp = VisualAcuity.lp();
      expect(vaLp.logMar, 2.70);

      // Low vision conversion: No Light Perception
      final vaNlp = VisualAcuity.nlp();
      expect(vaNlp.logMar, 3.00);
    });

    test('Accommodation & Near Add calculations (Hofstetter & Half-Amp Reserve)', () {
      // Age 40:
      // Min = 15 - 0.25*40 = 5.0 D
      // Expected = 18.5 - 0.30*40 = 6.5 D
      // Max = 25 - 0.40*40 = 9.0 D
      final acc40 = AccommodationResult.calculate(age: 40, workingDistanceCm: 40.0);
      expect(acc40.hofstetterMin, 5.0);
      expect(acc40.hofstetterExpected, 6.5);
      expect(acc40.hofstetterMax, 9.0);
      expect(acc40.accommodativeDemand, 2.5);
      // Amp in reserve (3.25 D) > Demand (2.5 D) -> Add is 0.00 D
      expect(acc40.recommendedAdd, 0.0);

      // Age 55 at 40cm (Demand = 2.5 D):
      // Expected = 18.5 - 0.30*55 = 2.0 D
      // Half-Amp Reserve = 1.0 D
      // Deficit = Demand - Half-Amp = 2.5 - 1.0 = +1.50 D
      final acc55 = AccommodationResult.calculate(age: 55, workingDistanceCm: 40.0);
      expect(acc55.hofstetterExpected, 2.0);
      expect(acc55.recommendedAdd, 1.50);

      // Patient with custom measured amplitude of 1.00 D at 33 cm (Demand = 3.00 D)
      // Half-amp reserve = 0.50 D
      // Suggested Add = 3.00 - 0.50 = +2.50 D
      final accCustom = AccommodationResult.calculate(
        age: 60,
        workingDistanceCm: 33.33,
        measuredAmp: 1.0,
      );
      expect(accCustom.recommendedAdd, 2.50);
    });

    test('Binocular AC/A Ratio calculations (Heterophoria & Gradient methods)', () {
      // Heterophoria method:
      // IPD = 64 mm (6.4 cm), Dist = 1 Eso (+1), Near = 3 Exo (-3), Working Dist = 40 cm (Demand = 2.5 D)
      // AC/A = 6.4 + (-3 - 1) / 2.5 = 6.4 - 1.6 = 4.80 Δ/D
      final acaHet = AcaRatioResult.calculate(
        ipdMm: 64.0,
        distancePhoriaDelta: 1.0,
        nearPhoriaDelta: -3.0,
        nearDistanceMeters: 0.40,
      );
      expect(acaHet.calculatedHeterophoriaRatio, closeTo(4.80, 0.01));
      expect(acaHet.category, AcaCategory.normal);

      // Convergence Excess (High AC/A with marked near esophoria):
      // Dist = 0 (ortho), Near = 12 Eso (+12)
      // AC/A = 6.0 + (12 - 0) / 2.5 = 6.0 + 4.8 = 10.8 Δ/D
      final acaHigh = AcaRatioResult.calculate(
        ipdMm: 60.0,
        distancePhoriaDelta: 0.0,
        nearPhoriaDelta: 12.0,
        nearDistanceMeters: 0.40,
      );
      expect(acaHigh.calculatedHeterophoriaRatio, closeTo(10.8, 0.01));
      expect(acaHigh.category, AcaCategory.high);

      // Gradient method:
      // Baseline near phoria = 2 eso (+2)
      // With +1.00 D lens: near phoria changes to 2 exo (-2)
      // AC/A = (2 - (-2)) / 1.0 = 4.0 Δ/D
      final acaGrad = AcaRatioResult.calculate(
        ipdMm: 64.0,
        distancePhoriaDelta: 0.0,
        nearPhoriaDelta: 2.0,
        gradientLensPower: 1.0,
        phoriaWithGradientLens: -2.0,
      );
      expect(acaGrad.gradientRatio, closeTo(4.0, 0.01));
      expect(acaGrad.category, AcaCategory.normal);
    });

    test('IOP & Central Corneal Thickness (CCT) nomograms (Ehlers, Dresden, Doughty)', () {
      // Normal corneal thickness: 545 µm, measured IOP 21.0 mmHg
      final iopNormal = CctIopResult.calculate(measuredIop: 21.0, cctMicrons: 545);
      expect(iopNormal.measuredIopMmHg, 21.0);
      expect(iopNormal.cctMicrons, 545);
      // Ehlers: diff = (545 - 520) / 10 = 2.5; corr = -0.7 * 2.5 = -1.75 -> -1.8; adj = 19.2
      expect(iopNormal.ehlersCorrection, -1.8);
      expect(iopNormal.ehlersAdjustedIop, 19.2);
      // Dresden: corr = (-0.0423 * 545) + 23.28 = 0.2265 -> 0.2; adj = 21.2
      expect(iopNormal.dresdenCorrection, 0.2);
      expect(iopNormal.dresdenAdjustedIop, 21.2);
      // Doughty: diff = (545 - 535) / 10 = 1.0; corr = -0.2 * 1.0 = -0.2; adj = 20.8
      expect(iopNormal.doughtyCorrection, -0.2);
      expect(iopNormal.doughtyAdjustedIop, 20.8);
      // Landmark pearl includes OHTS
      expect(iopNormal.ohtsClinicalPearl.contains('OHTS'), isTrue);

      // Thin cornea (470 µm, e.g. post-refractive or thin biomechanics):
      // True IOP is higher than measured by Goldmann
      final iopThin = CctIopResult.calculate(measuredIop: 16.0, cctMicrons: 470);
      expect(iopThin.ehlersCorrection, greaterThan(0.0));
      expect(iopThin.ehlersAdjustedIop, greaterThan(16.0));
      expect(iopThin.dresdenCorrection, greaterThan(0.0));
      expect(iopThin.dresdenAdjustedIop, greaterThan(16.0));

      // Thick cornea (610 µm, e.g. ocular hypertension artifact):
      // True IOP is lower than measured by Goldmann
      final iopThick = CctIopResult.calculate(measuredIop: 26.0, cctMicrons: 610);
      expect(iopThick.ehlersCorrection, lessThan(0.0));
      expect(iopThick.ehlersAdjustedIop, lessThan(26.0));
      expect(iopThick.dresdenCorrection, lessThan(0.0));
      expect(iopThick.dresdenAdjustedIop, lessThan(26.0));
    });

    test('WidgetSnapshotData preview and JSON serialization roundtrip', () {
      final preview = WidgetSnapshotData.preview(
        streak: 10,
        isComplete: true,
        drillsDone: 5,
      );

      expect(preview.streakDays, 10);
      expect(preview.isDailyComplete, isTrue);
      expect(preview.dailyDrillsCompleted, 5);
      expect(preview.dailyRxSphere, '+3.25');
      expect(preview.clinicalPearlTitle.isNotEmpty, isTrue);

      final json = preview.toJson();
      final roundtrip = WidgetSnapshotData.fromJson(json);

      expect(roundtrip.streakDays, preview.streakDays);
      expect(roundtrip.isDailyComplete, preview.isDailyComplete);
      expect(roundtrip.dailyDrillsCompleted, preview.dailyDrillsCompleted);
      expect(roundtrip.level, preview.level);
      expect(roundtrip.dailyRxSphere, preview.dailyRxSphere);
      expect(roundtrip.clinicalPearlTitle, preview.clinicalPearlTitle);
    });
  });

  group('Keratometry & Corneal Astigmatism Tests', () {
    test('With-The-Rule Corneal Astigmatism & Javal Rule calculation', () {
      final k = SingleEyeKeratometry.calculate(
        k1D: 43.00,
        k1Axis: 180,
        k2D: 44.50,
        k2Axis: 90,
      );

      expect(k.flatK, 43.00);
      expect(k.steepK, 44.50);
      expect(k.deltaK, 1.50);
      expect(k.meanK, 43.75);
      expect(k.isOrthogonal, isTrue);
      expect(k.astigmatismType, CornealAstigmatismType.withTheRule);
      // r = 337.5 / 43.0 = 7.8488 -> 7.85 mm
      expect(k.flatRadiusMm, 7.85);
      // Javal WTR: 1.25 * 1.50 - 0.50 = 1.375 -> rounds to -1.50 DC x 180
      expect(k.javalSpectacleCylinder, -1.50);
      expect(k.javalSpectacleAxis, 180);
    });

    test('Against-The-Rule Corneal Astigmatism & Javal Rule calculation', () {
      final k = SingleEyeKeratometry.calculate(
        k1D: 45.00,
        k1Axis: 180,
        k2D: 43.00,
        k2Axis: 90,
      );

      expect(k.flatK, 43.00);
      expect(k.flatAxis, 90);
      expect(k.steepK, 45.00);
      expect(k.steepAxis, 180);
      expect(k.deltaK, 2.00);
      expect(k.astigmatismType, CornealAstigmatismType.againstTheRule);
      // Javal ATR: 1.25 * 2.00 + 0.50 = 3.00 DC x 180
      expect(k.javalSpectacleCylinder, -3.00);
      expect(k.javalSpectacleAxis, 180);
    });

    test('Non-orthogonal Irregular Astigmatism detection', () {
      final k = SingleEyeKeratometry.calculate(
        k1D: 43.00,
        k1Axis: 180,
        k2D: 45.00,
        k2Axis: 65, // 65° separation, not 90°
      );

      expect(k.isOrthogonal, isFalse);
      expect(k.axisSeparation, 65);
      expect(k.astigmatismType, CornealAstigmatismType.irregular);
    });

    test('Bilateral Inter-Eye Variation & Asymmetry flagging', () {
      final od = SingleEyeKeratometry.calculate(
        k1D: 43.00,
        k1Axis: 180,
        k2D: 44.50,
        k2Axis: 90,
      );
      final os = SingleEyeKeratometry.calculate(
        k1D: 46.50,
        k1Axis: 165,
        k2D: 50.00,
        k2Axis: 75,
      );

      final report = KeratometryVariationReport.evaluate(od: od, os: os);

      // Mean K OD = 43.75, OS = 48.25 -> diff = 4.50 D (> 1.00 D)
      expect(report.interEyeMeanKDifference, 4.50);
      expect(report.hasSignificantAsymmetry, isTrue);
      expect(report.ectasiaRiskAssessment, contains('High Probability of Keratoconus'));
    });

    test('TranspositionCalculator Oblique Meridian Power (Euler Stokes formula)', () {
      const rx = Prescription(sphere: 2.00, cylinder: -2.00, axis: 180);
      
      final at180 = TranspositionCalculator.oblique(rx, 180);
      expect(at180.scalarResult, 2.00);

      final at90 = TranspositionCalculator.oblique(rx, 90);
      expect(at90.scalarResult, 0.00);

      final at45 = TranspositionCalculator.oblique(rx, 45);
      expect(at45.scalarResult, 1.00);
    });

    test('TranspositionCalculator Contact Lens & Near Add transposition', () {
      const distRx = Prescription(sphere: 1.00, cylinder: -0.50, axis: 90);
      final nearResult = TranspositionCalculator.nearAdd(distRx, 2.00);

      expect(nearResult.transposed!.sphere, 3.00);
      expect(nearResult.transposed!.cylinder, -0.50);
      expect(nearResult.transposed!.axis, 90);
      expect(nearResult.summary, contains('Near Rx: +3.00 / -0.50 × 90°'));

      const highMyope = Prescription(sphere: -8.00, cylinder: 0.00, axis: 180);
      final clResult = TranspositionCalculator.contactLens(highMyope, vertexDistanceMm: 12.0);
      // -8 / (1 - 0.012 * -8) = -8 / 1.096 = -7.30 -> rounds to -7.25
      expect(clResult.transposed!.sphere, -7.25);
    });
  });

  group('Dual-Eye Transposition & 3 Golden Rules Tests', () {
    test('Dual-Eye OD and OS simultaneous transposition', () {
      const od = Prescription(sphere: 2.00, cylinder: -1.50, axis: 85);
      const os = Prescription(sphere: 1.75, cylinder: -1.00, axis: 95);

      final odResult = TranspositionCalculator.simple(od);
      final osResult = TranspositionCalculator.simple(os);

      expect(odResult.transposed!.sphere, 0.50);
      expect(odResult.transposed!.cylinder, 1.50);
      expect(odResult.transposed!.axis, 175);

      expect(osResult.transposed!.sphere, 0.75);
      expect(osResult.transposed!.cylinder, 1.00);
      expect(osResult.transposed!.axis, 5);

      // Spherical Equivalent balance check
      final odSe = TranspositionCalculator.sphericalEquivalent(od);
      final osSe = TranspositionCalculator.sphericalEquivalent(os);
      expect(odSe.scalarResult, 1.25);
      expect(osSe.scalarResult, 1.25);
    });

    test('3 Golden Rules validation for simple transposition', () {
      const rx = Prescription(sphere: 3.50, cylinder: -2.00, axis: 140);
      final result = TranspositionCalculator.simple(rx);

      // Rule 1: Add algebraically: +3.50 + (-2.00) = +1.50
      expect(result.transposed!.sphere, 1.50);
      // Rule 2: Flip cylinder sign: -2.00 -> +2.00
      expect(result.transposed!.cylinder, 2.00);
      // Rule 3: Rotate axis: 140 - 90 = 50°
      expect(result.transposed!.axis, 50);
      expect(result.steps.length, 3);
    });
  });
}

