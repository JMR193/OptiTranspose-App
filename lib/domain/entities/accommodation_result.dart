/// Amplitude of accommodation calculation using Hofstetter's equations (1950)
/// and Near Reading Addition calculation (Half-Amplitude in Reserve rule).
class AccommodationResult {
  final int age;
  final double hofstetterMin;
  final double hofstetterExpected;
  final double hofstetterMax;
  final double workingDistanceCm;
  final double accommodativeDemand;
  final double recommendedAdd;
  final double nearPointCm;
  final double clearVisionFarCm;
  final double clearVisionNearCm;
  final bool isPresbyopic;

  const AccommodationResult({
    required this.age,
    required this.hofstetterMin,
    required this.hofstetterExpected,
    required this.hofstetterMax,
    required this.workingDistanceCm,
    required this.accommodativeDemand,
    required this.recommendedAdd,
    required this.nearPointCm,
    required this.clearVisionFarCm,
    required this.clearVisionNearCm,
    required this.isPresbyopic,
  });

  /// Evaluates accommodative amplitude and near add for given age and working distance.
  /// If [measuredAmp] is provided, uses that instead of Hofstetter's estimate.
  factory AccommodationResult.calculate({
    required int age,
    double workingDistanceCm = 40.0,
    double? measuredAmp,
  }) {
    final clampedAge = age.clamp(5, 80);

    // Hofstetter's three classical equations (1950):
    // Minimum line: 15 - 0.25 * age (clamped at 0)
    // Expected line: 18.5 - 0.30 * age (clamped at 0)
    // Maximum line: 25 - 0.40 * age (clamped at 0)
    final hMinRaw = 15.0 - (0.25 * clampedAge);
    final hExpRaw = 18.5 - (0.30 * clampedAge);
    final hMaxRaw = 25.0 - (0.40 * clampedAge);

    final hMin = (hMinRaw < 0 ? 0.0 : hMinRaw * 100).round() / 100.0;
    final hExp = (hExpRaw < 0 ? 0.0 : hExpRaw * 100).round() / 100.0;
    final hMax = (hMaxRaw < 0 ? 0.0 : hMaxRaw * 100).round() / 100.0;

    final effectiveAmp = measuredAmp ?? hExp;

    // Working distance demand: 1 / distance in metres
    final distanceMeters = workingDistanceCm / 100.0;
    final rawDemand = distanceMeters > 0 ? (1.0 / distanceMeters) : 2.50;
    final demand = (rawDemand * 100).round() / 100.0;

    // Standard optometric practice: Half the amplitude kept in reserve for comfort.
    // Near Add = Demand - (Amplitude / 2)
    // Rounded to standard 0.25 D ophthalmic lens steps.
    double rawAdd = demand - (effectiveAmp / 2.0);
    if (rawAdd < 0) rawAdd = 0.0;

    final roundedAdd = (rawAdd * 4).round() / 4.0;

    // Near point of accommodation (cm) without add: 100 / amp
    final nearPoint = effectiveAmp > 0 ? (100.0 / effectiveAmp).clamp(5.0, 300.0) : 300.0;

    // Clear vision range with the Add:
    // Far point with Add: 100 / Add (in cm)
    // Near point with Add: 100 / (Add + Amp) (in cm)
    final totalNearPower = roundedAdd + effectiveAmp;
    final farRange = roundedAdd > 0 ? (100.0 / roundedAdd).clamp(10.0, 200.0) : 1000.0;
    final nearRange = totalNearPower > 0 ? (100.0 / totalNearPower).clamp(5.0, 100.0) : 40.0;

    final presbyopic = clampedAge >= 40 || effectiveAmp < 4.0;

    return AccommodationResult(
      age: clampedAge,
      hofstetterMin: hMin,
      hofstetterExpected: hExp,
      hofstetterMax: hMax,
      workingDistanceCm: workingDistanceCm,
      accommodativeDemand: (demand * 100).round() / 100.0,
      recommendedAdd: roundedAdd,
      nearPointCm: (nearPoint * 10).round() / 10.0,
      clearVisionFarCm: (farRange * 10).round() / 10.0,
      clearVisionNearCm: (nearRange * 10).round() / 10.0,
      isPresbyopic: presbyopic,
    );
  }
}
