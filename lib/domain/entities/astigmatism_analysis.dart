import 'dart:math' as math;
import 'prescription.dart';

/// Clinical types of astigmatism based on where the two focal lines fall relative to the retina
enum AstigmatismType {
  simpleMyopic('Simple Myopic Astigmatism (SMA)', 'One focal line on retina, other in front (vitreous)'),
  compoundMyopic('Compound Myopic Astigmatism (CMA)', 'Both focal lines in front of retina (vitreous)'),
  mixed('Mixed Astigmatism (MA)', 'One focal line in front of retina, one behind retina'),
  simpleHyperopic('Simple Hyperopic Astigmatism (SHA)', 'One focal line on retina, other behind retina'),
  compoundHyperopic('Compound Hyperopic Astigmatism (CHA)', 'Both focal lines behind retina'),
  spherical('Spherical (No Astigmatism)', 'Single point focus on or off retina');

  final String title;
  final String description;
  const AstigmatismType(this.title, this.description);
}

/// Clinical axis classification
enum AstigmaticAxisType {
  withTheRule('With-The-Rule (WTR)', 'Steepest corneal curvature is vertical (minus cyl axis 180° ± 30°)'),
  againstTheRule('Against-The-Rule (ATR)', 'Steepest corneal curvature is horizontal (minus cyl axis 90° ± 30°)'),
  oblique('Oblique Astigmatism', 'Principal meridians lie between 31°–59° or 121°–149°'),
  none('None', 'Zero astigmatic cylinder');

  final String title;
  final String description;
  const AstigmaticAxisType(this.title, this.description);
}

/// Comprehensive optical and clinical astigmatism analysis
class AstigmatismAnalysis {
  final Prescription prescription;
  final AstigmatismType type;
  final AstigmaticAxisType axisType;

  /// Power in the two principal orthogonal meridians
  final double meridian1Power;
  final int meridian1Axis;
  final double meridian2Power;
  final int meridian2Axis;

  /// Conoid of Sturm parameters
  final double anteriorFocalPower; // The more plus (convergent) power = closer to lens
  final double posteriorFocalPower; // The less plus power = farther from lens
  final double intervalOfSturmDiopters; // |F1 - F2|
  final double circleOfLeastConfusion; // Spherical equivalent (F1 + F2)/2

  const AstigmatismAnalysis({
    required this.prescription,
    required this.type,
    required this.axisType,
    required this.meridian1Power,
    required this.meridian1Axis,
    required this.meridian2Power,
    required this.meridian2Axis,
    required this.anteriorFocalPower,
    required this.posteriorFocalPower,
    required this.intervalOfSturmDiopters,
    required this.circleOfLeastConfusion,
  });

  /// Factory analyzer from any spectacle prescription
  factory AstigmatismAnalysis.analyze(Prescription rx) {
    final sph = rx.sphere;
    final cyl = rx.cylinder;

    // Principal meridian powers:
    // Meridian along cylinder axis has power = Sphere
    // Meridian 90° away has power = Sphere + Cylinder
    final p1 = sph;
    final a1 = rx.axis;
    final p2 = sph + cyl;
    final a2 = rx.axis <= 90 ? rx.axis + 90 : rx.axis - 90;

    // Convert to minus-cylinder form for standardized axis categorization
    final rawMinusCylAxis = cyl <= 0 ? rx.axis : (rx.axis <= 90 ? rx.axis + 90 : rx.axis - 90);
    // Normalize axis 0° to 180° for standard optometric classification
    final minusCylAxis = rawMinusCylAxis == 0 ? 180 : rawMinusCylAxis;

    // Determine Axis classification (WTR, ATR, Oblique) based on minus cyl axis
    final AstigmaticAxisType axisClassification;
    if (cyl.abs() < 0.12) {
      axisClassification = AstigmaticAxisType.none;
    } else if ((minusCylAxis >= 150 && minusCylAxis <= 180) || (minusCylAxis >= 1 && minusCylAxis <= 30)) {
      axisClassification = AstigmaticAxisType.withTheRule;
    } else if (minusCylAxis >= 60 && minusCylAxis <= 120) {
      axisClassification = AstigmaticAxisType.againstTheRule;
    } else {
      axisClassification = AstigmaticAxisType.oblique;
    }

    // Determine Astigmatism Type (SMA, CMA, MA, SHA, CHA)
    // Note: A plus lens creates focus IN FRONT of retina; minus lens creates focus BEHIND retina.
    // In refractive terms (eye's refractive state):
    // If spectacle correction is minus, the eye is myopic (focus is in front of retina).
    // If spectacle correction is plus, the eye is hyperopic (focus is behind retina).
    // Specifically:
    // P1 and P2 represent correcting lens powers.
    // For the uncorrected eye:
    // A correcting power of 0.00 = emmetropic (on retina).
    // A negative correcting power (-D) = uncorrected eye has excessive plus -> focus in front of retina (myopic).
    // A positive correcting power (+D) = uncorrected eye has deficient plus -> focus behind retina (hyperopic).

    final AstigmatismType astigType;
    if (cyl.abs() < 0.12) {
      astigType = AstigmatismType.spherical;
    } else if (p1 == 0.0) {
      astigType = p2 < 0 ? AstigmatismType.simpleMyopic : AstigmatismType.simpleHyperopic;
    } else if (p2 == 0.0) {
      astigType = p1 < 0 ? AstigmatismType.simpleMyopic : AstigmatismType.simpleHyperopic;
    } else if (p1 < 0 && p2 < 0) {
      astigType = AstigmatismType.compoundMyopic;
    } else if (p1 > 0 && p2 > 0) {
      astigType = AstigmatismType.compoundHyperopic;
    } else {
      astigType = AstigmatismType.mixed;
    }

    // In correcting lens power notation:
    // A more negative lens corrects a more convergent eye whose focal line forms ANTERIORLY (closer to lens/cornea).
    // A more positive lens corrects a less convergent eye whose focal line forms POSTERIORLY.
    final anterior = math.min(p1, p2);
    final posterior = math.max(p1, p2);
    final interval = cyl.abs();
    final clc = sph + (cyl / 2);

    return AstigmatismAnalysis(
      prescription: rx,
      type: astigType,
      axisType: axisClassification,
      meridian1Power: p1,
      meridian1Axis: a1,
      meridian2Power: p2,
      meridian2Axis: a2,
      anteriorFocalPower: anterior,
      posteriorFocalPower: posterior,
      intervalOfSturmDiopters: interval,
      circleOfLeastConfusion: clc,
    );
  }

  /// Calculates the refractive power at any arbitrary angle θ (1° - 180°)
  /// using Euler's formula: F(θ) = F_sph + F_cyl * sin²(θ - axis)
  static double calculatePowerAtMeridian({
    required Prescription rx,
    required double angleDegrees,
  }) {
    final diffRad = (angleDegrees - rx.axis) * math.pi / 180.0;
    final sinVal = math.sin(diffRad);
    final power = rx.sphere + (rx.cylinder * sinVal * sinVal);
    return (power * 100).round() / 100.0; // round to 2 decimals
  }
}
