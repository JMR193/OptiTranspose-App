/// Robust numeric parser for ophthalmic prescriptions and measurements.
/// Handles international locales (comma vs period), Unicode minus signs,
/// dashes, leading pluses, and whitespace.
class OptiNumberParser {
  /// Clean a string representation of a numerical value for parsing.
  static String sanitize(String input) {
    return input
        .trim()
        .replaceAll(' ', '')
        .replaceAll(',', '.')
        .replaceAll('−', '-') // U+2212 Minus Sign
        .replaceAll('–', '-') // U+2013 En Dash
        .replaceAll('—', '-') // U+2014 Em Dash
        .replaceAll('﹣', '-') // U+FE63 Small Hyphen-Minus
        .replaceAll('－', '-'); // U+FF0D Fullwidth Hyphen-Minus
  }

  /// Safely attempts to parse a double from user input.
  /// Returns `null` if parsing fails.
  static double? tryParseDouble(String? input) {
    if (input == null) return null;
    final cleaned = sanitize(input);
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// Safely attempts to parse an integer (e.g. cylinder axis).
  /// Returns `null` if parsing fails.
  static int? tryParseInt(String? input) {
    if (input == null) return null;
    final cleaned = sanitize(input);
    if (cleaned.isEmpty) return null;
    // Handle cases where user typed e.g. "90.0" or "90°"
    final withoutDegree = cleaned.replaceAll('°', '');
    final asDouble = double.tryParse(withoutDegree);
    return asDouble?.round();
  }

  /// Parses a double or returns [fallback] if parsing fails.
  static double parseDoubleOrDefault(String? input, double fallback) {
    return tryParseDouble(input) ?? fallback;
  }

  /// Parses an integer or returns [fallback] if parsing fails.
  static int parseIntOrDefault(String? input, int fallback) {
    return tryParseInt(input) ?? fallback;
  }

  /// Normalizes an ophthalmic axis value to the 1°..180° range.
  /// Standard ophthalmic convention: 0° is equivalent to 180°.
  static int normalizeAxis(int axis) {
    var a = axis % 180;
    if (a <= 0) a += 180;
    return a;
  }

  /// Calculates the shortest angular distance between two ophthalmic axes (0° to 90°).
  static int axisDifference(int axisA, int axisB) {
    final normA = normalizeAxis(axisA);
    final normB = normalizeAxis(axisB);
    final diff = (normA - normB).abs();
    return diff > 90 ? 180 - diff : diff;
  }

  /// Checks if a user's input axis matches the target axis within [toleranceDeg].
  /// If [cylPower] magnitude is less than 0.12 D (spherical lens), axis is
  /// clinically arbitrary and passes automatically.
  /// If the lens has cylinder and [userAxis] is null or cannot be parsed, returns false.
  static bool isAxisMatch(int? userAxis, int correctAxis, {double cylPower = 1.0, int toleranceDeg = 1}) {
    if (cylPower.abs() < 0.12) {
      return true; // Spherical lens: any axis or omitted axis is acceptable
    }
    if (userAxis == null) return false;
    return axisDifference(userAxis, correctAxis) <= toleranceDeg;
  }
}
