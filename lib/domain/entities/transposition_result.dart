import 'dart:math' as math;
import 'package:equatable/equatable.dart';
import 'prescription.dart';

enum TranspositionType { simple, toric, sphericalEquivalent, oblique, vertex, contactLens, nearAdd }

/// A single step in the transposition calculation (for animated display)
class TranspositionStep extends Equatable {
  final String title;
  final String rule;
  final String calculation;
  final String result;
  final String? hint;

  const TranspositionStep({
    required this.title,
    required this.rule,
    required this.calculation,
    required this.result,
    this.hint,
  });

  @override
  List<Object?> get props => [title, result];
}

/// Full transposition result with all steps
class TranspositionResult extends Equatable {
  final Prescription original;
  final Prescription? transposed;
  final double? scalarResult; // For SE, vertex, etc.
  final TranspositionType type;
  final List<TranspositionStep> steps;
  final String summary;
  final DateTime timestamp;

  const TranspositionResult({
    required this.original,
    this.transposed,
    this.scalarResult,
    required this.type,
    required this.steps,
    required this.summary,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [original, type, timestamp];
}

/// Pure Dart transposition calculator
class TranspositionCalculator {
  /// Simple transposition: Plus ↔ Minus cylinder
  static TranspositionResult simple(Prescription rx) {
    if (rx.cylinder.abs() < 0.001) {
      // Pure spherical prescription
      return TranspositionResult(
        original: rx,
        transposed: rx,
        type: TranspositionType.simple,
        steps: [
          TranspositionStep(
            title: 'Spherical Lens',
            rule: 'A pure spherical lens (+0.00 cylinder) has uniform refractive power in all 360° meridians.',
            calculation: '${_fmt(rx.sphere)} DS',
            result: '${_fmt(rx.sphere)} DS',
            hint: 'Transposition applies to astigmatic (cylindrical) corrections. A sphere requires no transposition.',
          ),
        ],
        summary: 'Pure Sphere: ${_fmt(rx.sphere)} DS (Uniform power)',
        timestamp: DateTime.now(),
      );
    }

    // Step 1: New Sphere = Sphere + Cylinder (algebraic)
    final newSphere = rx.sphere + rx.cylinder;
    // Step 2: New Cylinder = flip sign
    final newCylinder = -rx.cylinder;
    // Step 3: New Axis = ±90 (with 0° normalized to 180°)
    final normalizedInputAxis = (rx.axis % 180 == 0) ? 180 : (rx.axis % 180);
    final newAxis = normalizedInputAxis <= 90 ? normalizedInputAxis + 90 : normalizedInputAxis - 90;

    final result = Prescription(sphere: newSphere, cylinder: newCylinder, axis: newAxis);

    final sphereStr = _fmt(rx.sphere);
    final cylStr = _fmt(rx.cylinder);
    final newSphStr = _fmt(newSphere);
    final newCylStr = _fmt(newCylinder);

    return TranspositionResult(
      original: rx,
      transposed: result,
      type: TranspositionType.simple,
      steps: [
        TranspositionStep(
          title: 'Step 1: New Sphere',
          rule: 'Algebraically add the original sphere and cylinder powers.',
          calculation: '$sphereStr + ($cylStr)',
          result: newSphStr,
          hint: 'Remember to keep the signs! This is algebraic addition.',
        ),
        TranspositionStep(
          title: 'Step 2: New Cylinder',
          rule: 'Change the sign of the cylinder (+ becomes −, or − becomes +).',
          calculation: 'Flip sign of ($cylStr)',
          result: newCylStr,
          hint: 'Only the sign changes — the magnitude stays the same.',
        ),
        TranspositionStep(
          title: 'Step 3: New Axis',
          rule: normalizedInputAxis <= 90
              ? 'Axis ≤ 90°, so add 90° to the original axis.'
              : 'Axis > 90°, so subtract 90° from the original axis.',
          calculation: normalizedInputAxis <= 90
              ? '$normalizedInputAxis° + 90°'
              : '$normalizedInputAxis° − 90°',
          result: '$newAxis°',
          hint: 'The result must always be between 1° and 180° in standard TABO notation.',
        ),
      ],
      summary: 'Transposed: ${result.formatted}',
      timestamp: DateTime.now(),
    );
  }

  /// Spherical Equivalent = Sphere + Cyl/2
  static TranspositionResult sphericalEquivalent(Prescription rx) {
    final se = rx.sphere + (rx.cylinder / 2);
    final halfCyl = rx.cylinder / 2;

    return TranspositionResult(
      original: rx,
      scalarResult: se,
      type: TranspositionType.sphericalEquivalent,
      steps: [
        TranspositionStep(
          title: 'Step 1: Half the Cylinder',
          rule: 'Divide the cylinder power by 2.',
          calculation: '${_fmt(rx.cylinder)} ÷ 2',
          result: _fmt(halfCyl),
          hint: 'The spherical equivalent places the circle of least confusion on the retina.',
        ),
        TranspositionStep(
          title: 'Step 2: Add to Sphere',
          rule: 'Algebraically add the half-cylinder to the sphere.',
          calculation: '${_fmt(rx.sphere)} + (${_fmt(halfCyl)})',
          result: _fmt(se),
          hint: 'The axis is discarded in a spherical equivalent calculation.',
        ),
      ],
      summary: 'SE = ${_fmt(se)} DS',
      timestamp: DateTime.now(),
    );
  }

  /// Vertex distance conversion: F2 = F1 / (1 - d·F1), d in mm
  /// For spherocylindrical lenses, both principal meridians are compensated.
  static TranspositionResult vertexDistance(Prescription rx, double vertexMm) {
    final dMetres = vertexMm / 1000;
    final f1 = rx.sphere;
    final f2 = rx.sphere + rx.cylinder;

    final denom1 = 1 - dMetres * f1;
    final newF1 = denom1.abs() < 1e-6 ? f1 : (f1 / denom1);
    final denom2 = 1 - dMetres * f2;
    final newF2 = rx.cylinder.abs() > 0.001
        ? (denom2.abs() < 1e-6 ? f2 : (f2 / denom2))
        : newF1;

    final newSphere = _roundTo25(newF1);
    final newCylRaw = newF2 - newF1;
    final newCylinder = rx.cylinder.abs() > 0.001 ? _roundTo25(newCylRaw) : 0.0;
    final newRx = Prescription(sphere: newSphere, cylinder: newCylinder, axis: rx.axis);

    final steps = <TranspositionStep>[
      TranspositionStep(
        title: 'Step 1: Convert Vertex Distance',
        rule: 'Convert vertex distance from millimetres to metres: d = mm ÷ 1000.',
        calculation: '$vertexMm mm ÷ 1000',
        result: '${dMetres.toStringAsFixed(3)} m',
      ),
      TranspositionStep(
        title: 'Step 2: Compensate Sphere Meridian (F₁)',
        rule: "F₁' = F₁ / (1 − d × F₁)",
        calculation: '${_fmt(f1)} / (1 − ${dMetres.toStringAsFixed(3)} × ${_fmt(f1)})',
        result: '${_fmt(newF1)} D → ${_fmt(newSphere)} D',
        hint: 'This is the effective power in the sphere meridian (axis ${rx.axis}°).',
      ),
    ];

    if (rx.cylinder.abs() > 0.001) {
      final perpAxis = rx.axis <= 90 ? rx.axis + 90 : rx.axis - 90;
      steps.add(
        TranspositionStep(
          title: 'Step 3: Compensate Cylinder Meridian (F₂)',
          rule: "F₂' = F₂ / (1 − d × F₂), where F₂ = Sphere + Cylinder",
          calculation: '${_fmt(f2)} / (1 − ${dMetres.toStringAsFixed(3)} × ${_fmt(f2)})',
          result: '${_fmt(newF2)} D at $perpAxis°',
          hint: 'Both principal meridians must be vertex-compensated independently.',
        ),
      );
      steps.add(
        TranspositionStep(
          title: 'Step 4: Reconstruct Cylindrical Rx',
          rule: "New Cyl = F₂' − F₁' at original axis",
          calculation: '${_fmt(newF2)} − (${_fmt(newF1)})',
          result: '${_fmt(newCylinder)} DC × ${rx.axis}°',
          hint: 'The cylinder axis remains at the original meridian.',
        ),
      );
    } else {
      steps.add(
        TranspositionStep(
          title: 'Step 3: Round to 0.25 D steps',
          rule: 'Round to the nearest 0.25 D as dispensed.',
          calculation: '${_fmt(newF1)} → round to 0.25 D',
          result: _fmt(newSphere),
        ),
      );
    }

    return TranspositionResult(
      original: rx,
      transposed: newRx,
      scalarResult: newSphere,
      type: TranspositionType.vertex,
      steps: steps,
      summary: 'Converted Rx: ${newRx.formatted}',
      timestamp: DateTime.now(),
    );
  }

  /// Toric transposition (surface form for laboratory surfacing)
  /// Toric transposition starts from MINUS cylinder notation.
  static TranspositionResult toric(Prescription rx, {double frontBaseCurve = 6.00}) {
    // If prescription is already in minus cylinder form, keep it.
    // Only transpose if cylinder is currently positive.
    final Prescription mc;
    final String step1Detail;

    if (rx.cylinder < 0) {
      mc = rx;
      step1Detail = 'Prescription is already in minus-cylinder form (${rx.formatted}). No preliminary transposition needed.';
    } else if (rx.cylinder > 0) {
      mc = simple(rx).transposed!;
      step1Detail = 'Transposed from plus-cylinder to minus-cylinder form: ${rx.formatted} → ${mc.formatted}.';
    } else {
      mc = rx;
      step1Detail = 'Prescription is purely spherical (${rx.formatted}). Base curve equals sphere power.';
    }

    final perpAxis = mc.axis <= 90 ? mc.axis + 90 : mc.axis - 90;

    // Laboratory meniscus back-surface toric surfacing:
    // Front surface is spherical: F1 = +6.00 D (Standard Tool Base Curve)
    // Back surface has two curves:
    // Ocular Base Curve (along cylinder axis) = Sphere - Front Base Curve
    // Ocular Cross Curve (perpendicular) = Ocular Base Curve + Cylinder
    final f1 = frontBaseCurve;
    final ocularBaseCurve = mc.sphere - f1;
    final ocularCrossCurve = ocularBaseCurve + mc.cylinder;

    return TranspositionResult(
      original: rx,
      transposed: mc,
      type: TranspositionType.toric,
      steps: [
        TranspositionStep(
          title: 'Step 1: Ensure Minus-Cylinder Form',
          rule: 'Toric transposition must start from minus-cylinder notation (universal laboratory standard).',
          calculation: step1Detail,
          result: mc.formatted,
          hint: 'Ophthalmic lens surfacing machinery surfaces toric curves on the concave back surface.',
        ),
        TranspositionStep(
          title: 'Step 2: Select Front Surface Base Curve (F₁)',
          rule: 'Standard ophthalmic meniscus base curve is typically +6.00 D (convex front surface).',
          calculation: 'F₁ = ${_fmt(f1)} DS',
          result: '${_fmt(f1)} DS',
          hint: 'The front spherical surface provides cosmetic bulge and controls oblique astigmatism.',
        ),
        TranspositionStep(
          title: 'Step 3: Calculate Ocular Back Base Curve (F₂ BC)',
          rule: 'Ocular Base Curve = Total Sphere Power − Front Surface Power (F₁).',
          calculation: '${_fmt(mc.sphere)} − (${_fmt(f1)})',
          result: '${_fmt(ocularBaseCurve)} D at ${mc.axis}°',
          hint: 'This curve is surfaced along the cylinder axis meridian (${mc.axis}°).',
        ),
        TranspositionStep(
          title: 'Step 4: Calculate Ocular Back Cross Curve (F₂ CC)',
          rule: 'Ocular Cross Curve = Ocular Base Curve + Cylinder Power.',
          calculation: '${_fmt(ocularBaseCurve)} + (${_fmt(mc.cylinder)})',
          result: '${_fmt(ocularCrossCurve)} D at $perpAxis°',
          hint: 'The cross curve is surfaced 90° away from the cylinder axis.',
        ),
      ],
      summary: 'Tool Spec: Front ${_fmt(f1)} DS  /  Back ${_fmt(ocularBaseCurve)} DC × ${mc.axis}° / ${_fmt(ocularCrossCurve)} DC × $perpAxis°',
      timestamp: DateTime.now(),
    );
  }

  /// Oblique meridian power calculation (Euler's / Stokes' formula)
  /// F(θ) = F_sph + F_cyl * sin²(θ - axis)
  static TranspositionResult oblique(Prescription rx, double thetaDegrees) {
    final deltaRad = (thetaDegrees - rx.axis).abs() * math.pi / 180.0;
    final sinVal = math.sin(deltaRad);
    final sinSquared = sinVal * sinVal;
    final addedCylPower = rx.cylinder * sinSquared;
    final totalPower = rx.sphere + addedCylPower;
    final roundedPower = (totalPower * 100).round() / 100.0;

    return TranspositionResult(
      original: rx,
      scalarResult: roundedPower,
      type: TranspositionType.oblique,
      steps: [
        TranspositionStep(
          title: 'Step 1: Identify Prescription & Target Meridian',
          rule: 'Euler\'s formula: F(θ) = F_sph + F_cyl × sin²(θ − α)',
          calculation: 'Sphere = ${_fmt(rx.sphere)}, Cyl = ${_fmt(rx.cylinder)}, Axis α = ${rx.axis}°, Target θ = ${thetaDegrees.toStringAsFixed(1)}°',
          result: 'Target Meridian: ${thetaDegrees.toStringAsFixed(1)}°',
          hint: 'The cylinder contributes zero power along its axis and 100% of its power 90° away.',
        ),
        TranspositionStep(
          title: 'Step 2: Calculate Angular Difference (Δθ)',
          rule: 'Δθ = |Target Meridian (θ) − Cylinder Axis (α)|',
          calculation: '|${thetaDegrees.toStringAsFixed(1)}° − ${rx.axis}°|',
          result: 'Δθ = ${(thetaDegrees - rx.axis).abs().toStringAsFixed(1)}°',
          hint: 'At Δθ = 0°, sin²(0°) = 0. At Δθ = 90°, sin²(90°) = 1.',
        ),
        TranspositionStep(
          title: 'Step 3: Compute Sine-Squared Weighting',
          rule: 'Weight = sin²(Δθ)',
          calculation: 'sin²(${(thetaDegrees - rx.axis).abs().toStringAsFixed(1)}°)',
          result: sinSquared.toStringAsFixed(4),
          hint: 'This determines the proportion of cylinder power active in the target meridian.',
        ),
        TranspositionStep(
          title: 'Step 4: Calculate Total Meridian Power',
          rule: 'F(θ) = F_sph + [F_cyl × sin²(Δθ)]',
          calculation: '${_fmt(rx.sphere)} + [${_fmt(rx.cylinder)} × ${sinSquared.toStringAsFixed(4)}]',
          result: '${_fmt(roundedPower)} D',
          hint: 'This is the true dioptric refractive power along the ${thetaDegrees.toStringAsFixed(1)}° meridian.',
        ),
      ],
      summary: 'Power at ${thetaDegrees.toStringAsFixed(1)}°: ${_fmt(roundedPower)} D',
      timestamp: DateTime.now(),
    );
  }

  /// Contact Lens vertex distance compensation (Spectacle plane → Corneal plane 0 mm)
  /// F_CL = F_spec / (1 - d * F_spec), where d is back vertex distance in meters.
  static TranspositionResult contactLens(Prescription rx, {double vertexDistanceMm = 12.0}) {
    // Contact lens conversion is vertex distance conversion to 0 mm:
    final vertexResult = vertexDistance(rx, vertexDistanceMm);
    final clRx = vertexResult.transposed ?? rx;

    return TranspositionResult(
      original: rx,
      transposed: clRx,
      scalarResult: clRx.sphere,
      type: TranspositionType.contactLens,
      steps: [
        TranspositionStep(
          title: 'Step 1: Determine Corneal Plane Vertex Shift',
          rule: 'Spectacle lens at ${vertexDistanceMm.toStringAsFixed(1)} mm moved to contact lens plane (0 mm).',
          calculation: 'Vertex shift d = ${vertexDistanceMm.toStringAsFixed(1)} mm (${(vertexDistanceMm / 1000).toStringAsFixed(4)} m)',
          result: 'd = ${(vertexDistanceMm / 1000).toStringAsFixed(4)} m',
          hint: 'Moving closer to the cornea requires MORE plus or LESS minus.',
        ),
        ...vertexResult.steps,
      ],
      summary: 'Contact Lens Rx (0 mm): ${clRx.formatted}',
      timestamp: DateTime.now(),
    );
  }

  /// Near addition calculation (Presbyopia distance + reading add)
  /// Reading Rx = (Dist Sphere + Add) / Dist Cyl x Axis
  /// Intermediate Rx = (Dist Sphere + Add / 2) / Dist Cyl x Axis
  static TranspositionResult nearAdd(Prescription rx, double addDiopters) {
    final nearSphere = rx.sphere + addDiopters;
    final interSphere = rx.sphere + (addDiopters / 2.0);

    final nearRx = Prescription(
      sphere: _roundTo25(nearSphere),
      cylinder: rx.cylinder,
      axis: rx.axis,
    );
    final interRx = Prescription(
      sphere: _roundTo25(interSphere),
      cylinder: rx.cylinder,
      axis: rx.axis,
    );

    return TranspositionResult(
      original: rx,
      transposed: nearRx,
      scalarResult: nearSphere,
      type: TranspositionType.nearAdd,
      steps: [
        TranspositionStep(
          title: 'Step 1: Identify Distance Rx & Presbyopic Add',
          rule: 'Reading Add is applied solely to the spherical component; cylinder and axis remain constant.',
          calculation: 'Distance: ${rx.formatted}, Near Add: +${addDiopters.toStringAsFixed(2)} D',
          result: '+${addDiopters.toStringAsFixed(2)} D Add',
          hint: 'Astigmatism does not change with accommodation or distance of regard.',
        ),
        TranspositionStep(
          title: 'Step 2: Calculate Reading (Near) Prescription',
          rule: 'Near Sphere = Distance Sphere + Full Add',
          calculation: '${_fmt(rx.sphere)} + (${_fmt(addDiopters)})',
          result: '${_fmt(nearRx.sphere)} DS',
          hint: 'Calibrated for standard reading distance (33–40 cm).',
        ),
        TranspositionStep(
          title: 'Step 3: Calculate Computer (Intermediate) Prescription',
          rule: 'Intermediate Sphere = Distance Sphere + (Add / 2)',
          calculation: '${_fmt(rx.sphere)} + (${_fmt(addDiopters / 2.0)})',
          result: '${_fmt(interRx.sphere)} DS',
          hint: 'Calibrated for screen/arm\'s length distance (60–70 cm).',
        ),
        TranspositionStep(
          title: 'Step 4: Formulate Final Prescriptions',
          rule: 'Combine new spherical power with original cylinder and axis.',
          calculation: 'Near: ${nearRx.formatted} | Intermediate: ${interRx.formatted}',
          result: nearRx.formatted,
          hint: 'Bifocal, trifocal, or progressive lens design specification.',
        ),
      ],
      summary: 'Near Rx: ${nearRx.formatted} (Intermediate: ${interRx.formatted})',
      timestamp: DateTime.now(),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  static String _fmt(double v) {
    if (v.isNaN || v.isInfinite) return 'Error';
    final rounded = _roundTo25(v);
    if (rounded.abs() < 1e-6) return '+0.00';
    return rounded > 0
        ? '+${rounded.toStringAsFixed(2)}'
        : rounded.toStringAsFixed(2);
  }

  static double _roundTo25(double v) => (v * 4).round() / 4;
}
