import 'dart:math' as math;

/// Clinical ranges for valid prescription values
class ClinicalRanges {
  static const double sphereMin = -30.00;
  static const double sphereMax = 30.00;
  static const double cylinderMin = -10.00;
  static const double cylinderMax = 10.00;
  static const double step = 0.25;
  static const int axisMin = 1;
  static const int axisMax = 180;

  // ANSI Z80.1 axis tolerances by cylinder power
  static double axisToleranceDeg(double cylinder) {
    final absCyl = cylinder.abs();
    if (absCyl <= 0.25) return 14;
    if (absCyl <= 0.50) return 7;
    if (absCyl <= 0.75) return 5;
    if (absCyl <= 1.50) return 3;
    return 2;
  }

  // Difficulty bands for random prescription generation
  static const Map<int, Map<String, double>> difficultyBands = {
    1: {'sphereAbs': 6, 'cylMax': 2.00, 'axisMultiple': 90},
    2: {'sphereAbs': 10, 'cylMax': 4.00, 'axisMultiple': 45},
    3: {'sphereAbs': 15, 'cylMax': 6.00, 'axisMultiple': 15},
    4: {'sphereAbs': 20, 'cylMax': 8.00, 'axisMultiple': 1},
    5: {'sphereAbs': 30, 'cylMax': 10.00, 'axisMultiple': 1},
  };

  // Near add values by age group
  static double typicalNearAdd(int age) {
    if (age < 40) return 0.0;
    if (age < 45) return 0.75;
    if (age < 50) return 1.25;
    if (age < 55) return 1.75;
    if (age < 60) return 2.00;
    if (age < 65) return 2.25;
    return 2.50;
  }
}

/// Formula constants used across the app
class FormulaConstants {
  /// Simple Transposition Step 1: New Sphere = Sphere + Cylinder
  static double newSphere(double sphere, double cylinder) => sphere + cylinder;

  /// Simple Transposition Step 2: New Cylinder = -Cylinder
  static double newCylinder(double cylinder) => -cylinder;

  /// Simple Transposition Step 3: New Axis = Axis ± 90°
  static int newAxis(int axis) {
    if (axis <= 90) return axis + 90;
    return axis - 90;
  }

  /// Spherical Equivalent = Sphere + Cylinder/2
  static double sphericalEquivalent(double sphere, double cylinder) =>
      sphere + (cylinder / 2);

  /// Vertex Distance Conversion
  /// d in metres, F1 in dioptres → F2 in dioptres
  static double vertexConversion(double f1, double dMm) {
    final d = dMm / 1000;
    return f1 / (1 - d * f1);
  }

  /// Power in oblique meridian using dart:math
  /// Dt = Ds + Dc × sin²(θ)
  /// θ = angle between cylinder axis and meridian of interest (degrees)
  static double obliquepower(double sphere, double cylinder, double thetaDeg) {
    final thetaRad = thetaDeg * math.pi / 180;
    final sinVal = math.sin(thetaRad);
    return sphere + cylinder * sinVal * sinVal;
  }
}
