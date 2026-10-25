import 'dart:math' as math;
import 'prescription.dart';

class AnsiAuditItem {
  final String parameter;
  final String orderedValue;
  final String measuredValue;
  final double variance;
  final double allowableTolerance;
  final String unit;
  final bool isPass;
  final String standardRule;

  const AnsiAuditItem({
    required this.parameter,
    required this.orderedValue,
    required this.measuredValue,
    required this.variance,
    required this.allowableTolerance,
    required this.unit,
    required this.isPass,
    required this.standardRule,
  });
}

/// ANSI Z80.1 Prescription Lens Compliance Verifier
class AnsiToleranceReport {
  final Prescription orderedRx;
  final Prescription measuredRx;
  final List<AnsiAuditItem> items;
  final bool overallPass;

  const AnsiToleranceReport({
    required this.orderedRx,
    required this.measuredRx,
    required this.items,
    required this.overallPass,
  });

  factory AnsiToleranceReport.evaluate({
    required Prescription ordered,
    required Prescription measured,
  }) {
    final items = <AnsiAuditItem>[];

    // 1. SPHERE TOLERANCE
    final orderedSph = ordered.sphere;
    final measuredSph = measured.sphere;
    final sphDiff = (measuredSph - orderedSph).abs();

    final double sphAllowable;
    final String sphRule;
    if (orderedSph.abs() <= 6.50) {
      sphAllowable = 0.13;
      sphRule = 'ANSI Z80.1-2020: ±0.13 D for powers up to ±6.50 D';
    } else {
      sphAllowable = (orderedSph.abs() * 0.02 * 100).round() / 100.0;
      sphRule = 'ANSI Z80.1-2020: ±2% for powers exceeding ±6.50 D';
    }
    final sphPass = (sphDiff - sphAllowable) <= 0.005; // float tolerance

    items.add(AnsiAuditItem(
      parameter: 'Sphere Power',
      orderedValue: ordered.sphereFormatted,
      measuredValue: measured.sphereFormatted,
      variance: (sphDiff * 100).round() / 100.0,
      allowableTolerance: sphAllowable,
      unit: 'D',
      isPass: sphPass,
      standardRule: sphRule,
    ));

    // 2. CYLINDER POWER TOLERANCE
    final orderedCyl = ordered.cylinder.abs();
    final measuredCyl = measured.cylinder.abs();
    final cylDiff = (measuredCyl - orderedCyl).abs();

    final double cylAllowable;
    final String cylRule;
    if (orderedCyl <= 2.00) {
      cylAllowable = 0.13;
      cylRule = 'ANSI Z80.1-2020: ±0.13 D for cyl power ≤ 2.00 D';
    } else if (orderedCyl <= 4.50) {
      cylAllowable = 0.15;
      cylRule = 'ANSI Z80.1-2020: ±0.15 D for cyl power 2.01–4.50 D';
    } else {
      cylAllowable = (orderedCyl * 0.04 * 100).round() / 100.0;
      cylRule = 'ANSI Z80.1-2020: ±4% for cyl power > 4.50 D';
    }
    final cylPass = (cylDiff - cylAllowable) <= 0.005;

    items.add(AnsiAuditItem(
      parameter: 'Cylinder Power',
      orderedValue: ordered.cylinderFormatted,
      measuredValue: measured.cylinderFormatted,
      variance: (cylDiff * 100).round() / 100.0,
      allowableTolerance: cylAllowable,
      unit: 'D',
      isPass: cylPass,
      standardRule: cylRule,
    ));

    // 3. AXIS ORIENTATION TOLERANCE
    // Handle 180° circular wrapping: |axis1 - axis2| or 180 - |axis1 - axis2|
    final rawAxisDiff = (measured.axis - ordered.axis).abs();
    final axisDiff = math.min(rawAxisDiff, 180 - rawAxisDiff).toDouble();

    final double axisAllowable;
    final String axisRule;
    final bool axisPass;

    if (orderedCyl < 0.12) {
      // Pure sphere has no principal cylinder axis
      axisAllowable = 180.0;
      axisRule = 'ANSI Z80.1-2020: N/A for spherical lenses (< 0.12 D cyl)';
      axisPass = true;
    } else if (orderedCyl <= 0.25) {
      axisAllowable = 14.0;
      axisRule = 'ANSI Z80.1-2020: ±14° for cylinder 0.12–0.25 D';
      axisPass = axisDiff <= axisAllowable;
    } else if (orderedCyl <= 0.50) {
      axisAllowable = 7.0;
      axisRule = 'ANSI Z80.1-2020: ±7° for cylinder 0.26–0.50 D';
      axisPass = axisDiff <= axisAllowable;
    } else if (orderedCyl <= 0.75) {
      axisAllowable = 5.0;
      axisRule = 'ANSI Z80.1-2020: ±5° for cylinder 0.51–0.75 D';
      axisPass = axisDiff <= axisAllowable;
    } else if (orderedCyl <= 1.50) {
      axisAllowable = 3.0;
      axisRule = 'ANSI Z80.1-2020: ±3° for cylinder 0.76–1.50 D';
      axisPass = axisDiff <= axisAllowable;
    } else {
      axisAllowable = 2.0;
      axisRule = 'ANSI Z80.1-2020: ±2° for cylinder > 1.50 D';
      axisPass = axisDiff <= axisAllowable;
    }

    items.add(AnsiAuditItem(
      parameter: 'Axis Orientation',
      orderedValue: '${ordered.axis}°',
      measuredValue: '${measured.axis}°',
      variance: axisDiff,
      allowableTolerance: axisAllowable,
      unit: '°',
      isPass: axisPass,
      standardRule: axisRule,
    ));

    final overall = items.every((item) => item.isPass);

    return AnsiToleranceReport(
      orderedRx: ordered,
      measuredRx: measured,
      items: items,
      overallPass: overall,
    );
  }
}
