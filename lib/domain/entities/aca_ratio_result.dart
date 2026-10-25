/// Binocular vision AC/A Ratio models and diagnostic classifications.
/// Sourced from standard clinical binocular vision literature (Scheiman & Wick).
enum AcaCategory {
  low, // < 3.0 Δ/D: Convergence Insufficiency or Divergence Insufficiency
  normal, // 3.0 to 5.0 Δ/D: Normal expected binocular response
  high, // > 5.0 Δ/D: Convergence Excess or Divergence Excess
}

class AcaRatioResult {
  final double ipdCm;
  final double distancePhoriaDelta; // + = Eso, - = Exo, 0 = Ortho
  final double nearPhoriaDelta; // + = Eso, - = Exo, 0 = Ortho
  final double nearDistanceMeters; // standard 0.40 m (2.50 D demand)

  final double calculatedHeterophoriaRatio;
  final double? gradientRatio;
  final double? gradientLensPower;
  final double? phoriaWithGradientLens;

  final AcaCategory category;
  final String clinicalInterpretation;
  final String diagnosticSyndrome;

  const AcaRatioResult({
    required this.ipdCm,
    required this.distancePhoriaDelta,
    required this.nearPhoriaDelta,
    required this.nearDistanceMeters,
    required this.calculatedHeterophoriaRatio,
    this.gradientRatio,
    this.gradientLensPower,
    this.phoriaWithGradientLens,
    required this.category,
    required this.clinicalInterpretation,
    required this.diagnosticSyndrome,
  });

  /// Heterophoria Method (Calculated):
  /// AC/A = IPD(cm) + (Near Phoria - Distance Phoria) / Accommodative Stimulus
  /// Convention: Eso is positive (+), Exo is negative (-).
  factory AcaRatioResult.calculate({
    required double ipdMm,
    required double distancePhoriaDelta,
    required double nearPhoriaDelta,
    double nearDistanceMeters = 0.40,
    double? gradientLensPower,
    double? phoriaWithGradientLens,
  }) {
    final ipdCm = ipdMm / 10.0;
    final stimulusD = nearDistanceMeters > 0 ? (1.0 / nearDistanceMeters) : 2.50;

    // AC/A = IPD + (H_n - H_d) / D
    final phoriaDiff = nearPhoriaDelta - distancePhoriaDelta;
    final calcRatio = ipdCm + (phoriaDiff / stimulusD);
    final roundedCalcRatio = (calcRatio * 10).round() / 10.0;

    // Gradient Method:
    // AC/A = (Near Phoria without lens - Near Phoria with lens) / Lens Power
    double? gradRatio;
    if (gradientLensPower != null &&
        gradientLensPower.abs() >= 0.25 &&
        phoriaWithGradientLens != null) {
      final diff = nearPhoriaDelta - phoriaWithGradientLens;
      final rawGrad = diff / gradientLensPower;
      gradRatio = (rawGrad.abs() * 10).round() / 10.0;
    }

    final ratioForCategory = gradRatio ?? roundedCalcRatio;
    final AcaCategory cat;
    if (ratioForCategory < 3.0) {
      cat = AcaCategory.low;
    } else if (ratioForCategory > 5.0) {
      cat = AcaCategory.high;
    } else {
      cat = AcaCategory.normal;
    }

    // Diagnostic Syndrome according to Scheiman & Wick:
    String syndrome;
    if (cat == AcaCategory.high) {
      if (nearPhoriaDelta > distancePhoriaDelta) {
        syndrome = 'Convergence Excess (high near esophoria)';
      } else {
        syndrome = 'Divergence Excess (high distance exophoria)';
      }
    } else if (cat == AcaCategory.low) {
      if (nearPhoriaDelta < distancePhoriaDelta) {
        syndrome = 'Convergence Insufficiency (high near exophoria)';
      } else {
        syndrome = 'Divergence Insufficiency (high distance esophoria)';
      }
    } else {
      if (nearPhoriaDelta.abs() <= 2.0 && distancePhoriaDelta.abs() <= 2.0) {
        syndrome = 'Normal Binocular Alignment (Ortho / low phoria)';
      } else if (nearPhoriaDelta < -3.0) {
        syndrome = 'Basic Exophoria (equal exo at distance and near)';
      } else if (nearPhoriaDelta > 3.0) {
        syndrome = 'Basic Esophoria (equal eso at distance and near)';
      } else {
        syndrome = 'Normal AC/A Ratio Range';
      }
    }

    const interpretation =
        'The Heterophoria method typically yields higher values than the Gradient method for the same patient because bringing a target to 40 cm activates proximal convergence in addition to accommodative convergence. The Gradient method keeps distance fixed, isolating pure accommodative convergence.';

    return AcaRatioResult(
      ipdCm: ipdCm,
      distancePhoriaDelta: distancePhoriaDelta,
      nearPhoriaDelta: nearPhoriaDelta,
      nearDistanceMeters: nearDistanceMeters,
      calculatedHeterophoriaRatio: roundedCalcRatio,
      gradientRatio: gradRatio,
      gradientLensPower: gradientLensPower,
      phoriaWithGradientLens: phoriaWithGradientLens,
      category: cat,
      clinicalInterpretation: interpretation,
      diagnosticSyndrome: syndrome,
    );
  }
}
