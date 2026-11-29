import 'dart:math' as math;

/// Corneal astigmatism type based on the orientation of the steepest meridian
enum CornealAstigmatismType {
  withTheRule('With-The-Rule (WTR)', 'Steepest meridian is vertical (60°–120°). Correcting minus cyl axis is horizontal ~180°.'),
  againstTheRule('Against-The-Rule (ATR)', 'Steepest meridian is horizontal (150°–180° or 1°–30°). Correcting minus cyl axis is vertical ~90°.'),
  oblique('Oblique Astigmatism', 'Principal meridians lie between 31°–59° or 121°–149°.'),
  spherical('Spherical Cornea', 'Minimal or zero corneal toricity (ΔK < 0.25 D).'),
  irregular('Irregular / Non-Orthogonal', 'Principal meridians deviate from 90° orthogonality (> 5° difference).');

  final String title;
  final String description;
  const CornealAstigmatismType(this.title, this.description);
}

/// Clinical classification of corneal curvature steepness
enum CornealCurvatureClassification {
  flat('Flat Cornea (Cornea Plana / Post-Refractive)', 'Average K < 41.50 D. Requires flat contact lens base curves.'),
  normal('Normal Corneal Curvature', 'Average K between 41.50 D and 45.00 D (typical human adult range).'),
  steep('Steep Cornea (Keratoconus Suspect)', 'Average K 46.50 D to 50.00 D. Evaluate for subclinical ectasia.'),
  keratoconusModerate('Moderate Keratoconus / Ectasia', 'Steep K 50.00 D to 55.00 D. Significant apical protrustion.'),
  keratoconusSevere('Severe Keratoconus', 'Steep K > 55.00 D. High risk of apical scarring or hydrops.');

  final String title;
  final String description;
  const CornealCurvatureClassification(this.title, this.description);
}

/// Single eye keratometry measurement
class SingleEyeKeratometry {
  final double k1Diopters; // Flat or Meridian 1 (e.g. 43.00 D)
  final int k1Axis;        // Axis 1 (e.g. 180°)
  final double k2Diopters; // Steep or Meridian 2 (e.g. 44.50 D)
  final int k2Axis;        // Axis 2 (e.g. 90°)

  final double flatK;
  final int flatAxis;
  final double steepK;
  final int steepAxis;

  final double deltaK;             // |K2 - K1| in Diopters
  final double meanK;              // (K1 + K2) / 2
  final double flatRadiusMm;       // 337.5 / flatK
  final double steepRadiusMm;      // 337.5 / steepK

  double get k1D => k1Diopters;
  double get k2D => k2Diopters;

  final bool isOrthogonal;         // Whether axes are 90° ± 5° apart
  final int axisSeparation;        // Actual angular separation
  final CornealAstigmatismType astigmatismType;
  final CornealCurvatureClassification curvatureClass;

  /// Javal's Rule predicted spectacle cylinder
  final double javalSpectacleCylinder;
  final int javalSpectacleAxis;
  final String javalRuleFormula;

  /// Recommended RGP/Soft Contact Lens Base Curve
  final double recommendedClBaseCurveMm;

  const SingleEyeKeratometry({
    required this.k1Diopters,
    required this.k1Axis,
    required this.k2Diopters,
    required this.k2Axis,
    required this.flatK,
    required this.flatAxis,
    required this.steepK,
    required this.steepAxis,
    required this.deltaK,
    required this.meanK,
    required this.flatRadiusMm,
    required this.steepRadiusMm,
    required this.isOrthogonal,
    required this.axisSeparation,
    required this.astigmatismType,
    required this.curvatureClass,
    required this.javalSpectacleCylinder,
    required this.javalSpectacleAxis,
    required this.javalRuleFormula,
    required this.recommendedClBaseCurveMm,
  });

  factory SingleEyeKeratometry.calculate({
    required double k1D,
    required int k1Axis,
    required double k2D,
    required int k2Axis,
  }) {
    final normK1Axis = (k1Axis % 180 == 0) ? 180 : (k1Axis % 180);
    final normK2Axis = (k2Axis % 180 == 0) ? 180 : (k2Axis % 180);

    final double flatKVal;
    final int flatAxisVal;
    final double steepKVal;
    final int steepAxisVal;

    if (k1D <= k2D) {
      flatKVal = k1D;
      flatAxisVal = normK1Axis;
      steepKVal = k2D;
      steepAxisVal = normK2Axis;
    } else {
      flatKVal = k2D;
      flatAxisVal = normK2Axis;
      steepKVal = k1D;
      steepAxisVal = normK1Axis;
    }

    final delta = ((steepKVal - flatKVal) * 100).round() / 100.0;
    final mean = (((flatKVal + steepKVal) / 2.0) * 100).round() / 100.0;

    // Standard optical index of refraction for keratometry: n = 1.3375
    // r = (1.3375 - 1.0) * 1000 / K = 337.5 / K
    final flatR = (flatKVal > 0 ? (337.5 / flatKVal) * 100 : 0.0).round() / 100.0;
    final steepR = (steepKVal > 0 ? (337.5 / steepKVal) * 100 : 0.0).round() / 100.0;

    // Check orthogonality: |axis1 - axis2| or 180 - |axis1 - axis2|
    final rawDiff = (normK1Axis - normK2Axis).abs();
    final separation = math.min(rawDiff, 180 - rawDiff);
    final isOrtho = (separation - 90).abs() <= 5;

    // Determine Astigmatism Type
    final CornealAstigmatismType type;
    if (delta < 0.25) {
      type = CornealAstigmatismType.spherical;
    } else if (!isOrtho) {
      type = CornealAstigmatismType.irregular;
    } else if (steepAxisVal >= 60 && steepAxisVal <= 120) {
      type = CornealAstigmatismType.withTheRule;
    } else if ((steepAxisVal >= 150 && steepAxisVal <= 180) || (steepAxisVal >= 1 && steepAxisVal <= 30)) {
      type = CornealAstigmatismType.againstTheRule;
    } else {
      type = CornealAstigmatismType.oblique;
    }

    // Determine Curvature Classification
    final CornealCurvatureClassification curvClass;
    if (steepKVal > 55.00) {
      curvClass = CornealCurvatureClassification.keratoconusSevere;
    } else if (steepKVal >= 50.00) {
      curvClass = CornealCurvatureClassification.keratoconusModerate;
    } else if (steepKVal >= 46.50 || delta >= 3.50) {
      curvClass = CornealCurvatureClassification.steep;
    } else if (mean < 41.50) {
      curvClass = CornealCurvatureClassification.flat;
    } else {
      curvClass = CornealCurvatureClassification.normal;
    }

    // Javal's Rule: Spectacle Cyl = 1.25 * (Corneal Astigmatism) - 0.50 D ATR
    // (internal physiological lenticular astigmatism is ~ -0.50 DC x 90° ATR)
    // In minus cylinder form:
    // If WTR: Spectacle Cyl = 1.25 * deltaK - 0.50 D at flat axis
    // If ATR: Spectacle Cyl = 1.25 * deltaK + 0.50 D at steep axis
    double javalCyl;
    int javalAxis;
    String formula;

    if (type == CornealAstigmatismType.withTheRule) {
      final raw = (1.25 * delta) - 0.50;
      javalCyl = -math.max(0.0, (raw * 4).round() / 4.0);
      javalAxis = flatAxisVal;
      formula = 'Javal (WTR): Cyl = 1.25 × ($delta D) − 0.50 D = ${javalCyl.toStringAsFixed(2)} DC × $javalAxis°';
    } else if (type == CornealAstigmatismType.againstTheRule) {
      final raw = (1.25 * delta) + 0.50;
      javalCyl = -(raw * 4).round() / 4.0;
      javalAxis = steepAxisVal;
      formula = 'Javal (ATR): Cyl = 1.25 × ($delta D) + 0.50 D = ${javalCyl.toStringAsFixed(2)} DC × $javalAxis°';
    } else if (type == CornealAstigmatismType.oblique) {
      final raw = 1.25 * delta;
      javalCyl = -(raw * 4).round() / 4.0;
      javalAxis = flatAxisVal;
      formula = 'Javal (Oblique): Cyl = 1.25 × ($delta D) = ${javalCyl.toStringAsFixed(2)} DC × $javalAxis°';
    } else {
      javalCyl = 0.0;
      javalAxis = 180;
      formula = 'Spherical cornea (ΔK < 0.25 D): Spectacle cylinder guided by internal lenticular astigmatism (~ -0.50 DC × 90°).';
    }

    // Contact Lens Base Curve (Fit on K rule for RGP / Soft lenses):
    // Soft lenses typically fit ~0.6–0.8 mm flatter than flat K radius
    // RGP alignment fit is typically on flat K radius
    final clBaseCurve = ((flatR + 0.10) * 10).round() / 10.0;

    return SingleEyeKeratometry(
      k1Diopters: k1D,
      k1Axis: normK1Axis,
      k2Diopters: k2D,
      k2Axis: normK2Axis,
      flatK: flatKVal,
      flatAxis: flatAxisVal,
      steepK: steepKVal,
      steepAxis: steepAxisVal,
      deltaK: delta,
      meanK: mean,
      flatRadiusMm: flatR,
      steepRadiusMm: steepR,
      isOrthogonal: isOrtho,
      axisSeparation: separation,
      astigmatismType: type,
      curvatureClass: curvClass,
      javalSpectacleCylinder: javalCyl,
      javalSpectacleAxis: javalAxis,
      javalRuleFormula: formula,
      recommendedClBaseCurveMm: clBaseCurve,
    );
  }
}

/// Bilateral Keratometry Variation & Asymmetry Analyzer
class KeratometryVariationReport {
  final SingleEyeKeratometry od;
  final SingleEyeKeratometry os;

  final double interEyeMeanKDifference;     // |MeanK_OD - MeanK_OS|
  final double interEyeDeltaKDifference;    // |DeltaK_OD - DeltaK_OS|
  final bool hasSignificantAsymmetry;      // Difference > 1.00 D
  final String ectasiaRiskAssessment;
  final List<String> clinicalPearls;

  const KeratometryVariationReport({
    required this.od,
    required this.os,
    required this.interEyeMeanKDifference,
    required this.interEyeDeltaKDifference,
    required this.hasSignificantAsymmetry,
    required this.ectasiaRiskAssessment,
    required this.clinicalPearls,
  });

  factory KeratometryVariationReport.evaluate({
    required SingleEyeKeratometry od,
    required SingleEyeKeratometry os,
  }) {
    final meanDiff = ((od.meanK - os.meanK).abs() * 100).round() / 100.0;
    final deltaDiff = ((od.deltaK - os.deltaK).abs() * 100).round() / 100.0;

    final hasAsymmetry = meanDiff >= 1.00 || deltaDiff >= 1.25;

    final pearls = <String>[];
    String risk;

    if (od.steepK > 47.0 || os.steepK > 47.0 || hasAsymmetry || !od.isOrthogonal || !os.isOrthogonal) {
      if (od.steepK >= 48.0 || os.steepK >= 48.0 || (hasAsymmetry && (od.steepK >= 47.0 || os.steepK >= 47.0))) {
        risk = 'High Probability of Keratoconus / Corneal Ectasia (Steep K >= 48.00 D or High Asymmetry)';
        pearls.add('Apical corneal steepening exceeds normal physiological limits. Corneal topography / tomography (Pentacam/Orbscan) strongly indicated.');
      } else {
        risk = 'Subclinical Keratoconus / Ectasia Suspect (Asymmetry or Steep K > 46.50 D)';
        pearls.add('Inter-eye asymmetry > 1.00 D is the #1 early screening indicator for forme fruste keratoconus according to the Collaborative Longitudinal Evaluation of Keratoconus (CLEK) study.');
      }
    } else {
      risk = 'Normal Physiological Bilateral Symmetry';
      pearls.add('Bilateral corneal curvature and toricity are within standard physiological symmetry.');
    }

    if (!od.isOrthogonal || !os.isOrthogonal) {
      pearls.add('Non-orthogonal principal meridians detected: Principal optical planes deviate from 90° by >5°. This indicates irregular corneal astigmatism, not fully correctable by standard spherocylindrical spectacle lenses.');
    }

    pearls.add('Javal’s Rule accounts for the anatomical reality that the crystalline lens typically produces approximately -0.50 DC × 90° of physiological ATR astigmatism, counteracting WTR corneal cylinder.');

    return KeratometryVariationReport(
      od: od,
      os: os,
      interEyeMeanKDifference: meanDiff,
      interEyeDeltaKDifference: deltaDiff,
      hasSignificantAsymmetry: hasAsymmetry,
      ectasiaRiskAssessment: risk,
      clinicalPearls: pearls,
    );
  }
}
