/// Nomograms for Intraocular Pressure (IOP) adjustment based on Central Corneal Thickness (CCT).
/// Includes Ehlers (1975), Dresden/Kohlhaas (2006), and Doughty & Zaman (2000),
/// with clinical perspective from the landmark Ocular Hypertension Treatment Study (OHTS).
class CctIopResult {
  final double measuredIopMmHg;
  final int cctMicrons; // standard normal central corneal thickness ~ 545 µm

  final double ehlersAdjustedIop;
  final double dresdenAdjustedIop;
  final double doughtyAdjustedIop;

  final double ehlersCorrection;
  final double dresdenCorrection;
  final double doughtyCorrection;

  final String ohtsClinicalPearl;

  const CctIopResult({
    required this.measuredIopMmHg,
    required this.cctMicrons,
    required this.ehlersAdjustedIop,
    required this.dresdenAdjustedIop,
    required this.doughtyAdjustedIop,
    required this.ehlersCorrection,
    required this.dresdenCorrection,
    required this.doughtyCorrection,
    required this.ohtsClinicalPearl,
  });

  factory CctIopResult.calculate({
    required double measuredIop,
    required int cctMicrons,
  }) {
    final cct = cctMicrons.clamp(400, 700);

    // 1. Ehlers Nomogram (1975):
    // Assumes 520 µm reference thickness.
    // 0.7 mmHg per 10 µm difference:
    // If cornea > 520, true IOP is lower (correction is negative).
    // If cornea < 520, true IOP is higher (correction is positive).
    final ehlersDiff10 = (cct - 520) / 10.0;
    final ehlersCorr = ((-0.7 * ehlersDiff10) * 10).round() / 10.0;
    final ehlersAdj = ((measuredIop + ehlersCorr) * 10).round() / 10.0;

    // 2. Dresden / Kohlhaas Nomogram (2006):
    // Formula: ΔIOP = -0.0423 * CCT + 23.28 (around 550 µm reference, ~1 mmHg per 24 µm)
    final dresdenCorrRaw = (-0.0423 * cct) + 23.28;
    final dresdenCorr = (dresdenCorrRaw * 10).round() / 10.0;
    final dresdenAdj = ((measuredIop + dresdenCorr) * 10).round() / 10.0;

    // 3. Doughty & Zaman (2000):
    // ~0.2 mmHg per 10 µm difference from 535 µm reference in normal eyes
    final doughtyDiff10 = (cct - 535) / 10.0;
    final doughtyCorr = ((-0.2 * doughtyDiff10) * 10).round() / 10.0;
    final doughtyAdj = ((measuredIop + doughtyCorr) * 10).round() / 10.0;

    const pearl =
        'Major multicenter clinical trials (OHTS and EMGT) demonstrated that adjusting measured IOP by mathematical CCT formulas does not improve predictive accuracy for open-angle glaucoma development. Instead, a thin central cornea (<555 µm) is an independent biological risk factor for glaucoma progression, regardless of the tonometry reading.';

    return CctIopResult(
      measuredIopMmHg: measuredIop,
      cctMicrons: cct,
      ehlersAdjustedIop: ehlersAdj,
      dresdenAdjustedIop: dresdenAdj,
      doughtyAdjustedIop: doughtyAdj,
      ehlersCorrection: ehlersCorr,
      dresdenCorrection: dresdenCorr,
      doughtyCorrection: doughtyCorr,
      ohtsClinicalPearl: pearl,
    );
  }
}
