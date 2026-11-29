import 'dart:math' as math;
import 'prescription.dart';
import 'astigmatism_analysis.dart';

enum HorizontalBase { inBase, outBase, none }
enum VerticalBase { upBase, downBase, none }

/// Result of Prentice's Rule calculation: Δ = c * F
class PrenticeResult {
  final Prescription prescription;
  final double horizontalDecentrationMm; // positive = outward (temporal), negative = inward (nasal)
  final double verticalDecentrationMm; // positive = upward (superior), negative = downward (inferior)

  final double horizontalPrismDelta;
  final HorizontalBase horizontalBase;

  final double verticalPrismDelta;
  final VerticalBase verticalBase;

  final double resultantPrismDelta;
  final double resultantAngleDegrees;

  final bool meetsAnsiHorizontal;
  final bool meetsAnsiVertical;

  const PrenticeResult({
    required this.prescription,
    required this.horizontalDecentrationMm,
    required this.verticalDecentrationMm,
    required this.horizontalPrismDelta,
    required this.horizontalBase,
    required this.verticalPrismDelta,
    required this.verticalBase,
    required this.resultantPrismDelta,
    required this.resultantAngleDegrees,
    required this.meetsAnsiHorizontal,
    required this.meetsAnsiVertical,
  });

  /// Calculate Prentice's induced prism
  /// isRightEye: defaults to true (OD).
  factory PrenticeResult.calculate({
    required Prescription prescription,
    required double horizontalDecentrationMm,
    required double verticalDecentrationMm,
    bool isRightEye = true,
  }) {
    // 1. Calculate power in 180° meridian (for horizontal decentration)
    final f180 = AstigmatismAnalysis.calculatePowerAtMeridian(rx: prescription, angleDegrees: 180.0);

    // 2. Calculate power in 90° meridian (for vertical decentration)
    final f90 = AstigmatismAnalysis.calculatePowerAtMeridian(rx: prescription, angleDegrees: 90.0);

    // c in cm = mm / 10
    final cHorizontalCm = horizontalDecentrationMm.abs() / 10.0;
    final cVerticalCm = verticalDecentrationMm.abs() / 10.0;

    // Δ = c * F
    final rawHPrism = (cHorizontalCm * f180.abs());
    final rawVPrism = (cVerticalCm * f90.abs());

    final hPrism = (rawHPrism * 100).round() / 100.0;
    final vPrism = (rawVPrism * 100).round() / 100.0;

    // Determine Base Direction:
    // Plus lens behaves like two prisms base-to-base (thickest at optical center):
    // Decentering optical center temporal (out) places the thick prism base temporal to the pupil -> Base Out (BO).
    // Standard rule:
    // Decentration out (temporal):
    //   Plus lens: Base Out (BO)
    //   Minus lens: Base In (BI)
    // Decentration in (nasal):
    //   Plus lens: Base In (BI)
    //   Minus lens: Base Out (BO)
    // Decentration up (superior):
    //   Plus lens: Base Up (BU)
    //   Minus lens: Base Down (BD)
    // Decentration down (inferior):
    //   Plus lens: Base Down (BD)
    //   Minus lens: Base Up (BU)

    HorizontalBase hBase = HorizontalBase.none;
    if (hPrism > 0.05) {
      if (horizontalDecentrationMm > 0) {
        // Temporal / Outward decentration
        hBase = f180 >= 0 ? HorizontalBase.outBase : HorizontalBase.inBase;
      } else {
        // Nasal / Inward decentration
        hBase = f180 >= 0 ? HorizontalBase.inBase : HorizontalBase.outBase;
      }
    }

    VerticalBase vBase = VerticalBase.none;
    if (vPrism > 0.05) {
      if (verticalDecentrationMm > 0) {
        // Upward decentration
        vBase = f90 >= 0 ? VerticalBase.upBase : VerticalBase.downBase;
      } else {
        // Downward decentration
        vBase = f90 >= 0 ? VerticalBase.downBase : VerticalBase.upBase;
      }
    }

    // Resultant oblique prism: R = sqrt(H^2 + V^2)
    final resultant = math.sqrt(hPrism * hPrism + vPrism * vPrism);
    final resultantRounded = (resultant * 100).round() / 100.0;

    // Signed horizontal component (OD: Out is +x / right, In is -x / left; OS: reverse)
    double vx = 0;
    if (hBase == HorizontalBase.outBase) {
      vx = isRightEye ? hPrism : -hPrism;
    } else if (hBase == HorizontalBase.inBase) {
      vx = isRightEye ? -hPrism : hPrism;
    }

    // Signed vertical component (Up is +y / superior, Down is -y / inferior)
    double vy = 0;
    if (vBase == VerticalBase.upBase) {
      vy = vPrism;
    } else if (vBase == VerticalBase.downBase) {
      vy = -vPrism;
    }

    final double angleRad = (vx == 0 && vy == 0) ? 0.0 : math.atan2(vy, vx);
    var angleDeg = (angleRad * 180 / math.pi).roundToDouble();
    if (angleDeg < 0) angleDeg += 360.0;

    // ANSI Z80.1: Horizontal prism tolerance is 0.67Δ; Vertical tolerance is 0.33Δ
    final ansiH = hPrism <= 0.67;
    final ansiV = vPrism <= 0.33;

    return PrenticeResult(
      prescription: prescription,
      horizontalDecentrationMm: horizontalDecentrationMm,
      verticalDecentrationMm: verticalDecentrationMm,
      horizontalPrismDelta: hPrism,
      horizontalBase: hBase,
      verticalPrismDelta: vPrism,
      verticalBase: vBase,
      resultantPrismDelta: resultantRounded,
      resultantAngleDegrees: angleDeg,
      meetsAnsiHorizontal: ansiH,
      meetsAnsiVertical: ansiV,
    );
  }

  String get horizontalFormatted {
    if (horizontalBase == HorizontalBase.none || horizontalPrismDelta == 0) return '0.00Δ (None)';
    final baseStr = horizontalBase == HorizontalBase.inBase ? 'BI (Base In)' : 'BO (Base Out)';
    return '${horizontalPrismDelta.toStringAsFixed(2)}Δ $baseStr';
  }

  String get verticalFormatted {
    if (verticalBase == VerticalBase.none || verticalPrismDelta == 0) return '0.00Δ (None)';
    final baseStr = verticalBase == VerticalBase.upBase ? 'BU (Base Up)' : 'BD (Base Down)';
    return '${verticalPrismDelta.toStringAsFixed(2)}Δ $baseStr';
  }
}
