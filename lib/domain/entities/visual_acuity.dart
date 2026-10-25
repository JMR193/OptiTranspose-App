import 'dart:math' as math;

/// Visual Acuity notation models and bidirectional conversions.
/// Sourced from standard ophthalmic literature (Bailey-Lovie 1976, Schulze-Bonsel 2006, Moussa 2021).
class VisualAcuity {
  final double decimal;
  final double logMar;
  final int etdrsLetters;
  final String snellenFt;
  final String snellenM;
  final String? lowVision;

  const VisualAcuity({
    required this.decimal,
    required this.logMar,
    required this.etdrsLetters,
    required this.snellenFt,
    required this.snellenM,
    this.lowVision,
  });

  /// Snellen Foot standard discrete rows
  static const List<(int denom, String label)> standardSnellenFt = [
    (10, '20/10'),
    (15, '20/15'),
    (20, '20/20'),
    (25, '20/25'),
    (30, '20/30'),
    (40, '20/40'),
    (50, '20/50'),
    (60, '20/60'),
    (70, '20/70'),
    (80, '20/80'),
    (100, '20/100'),
    (125, '20/125'),
    (160, '20/160'),
    (200, '20/200'),
    (300, '20/300'),
    (400, '20/400'),
  ];

  /// Construct from standard Decimal Acuity (e.g. 1.0 for 20/20, 0.5 for 20/40)
  factory VisualAcuity.fromDecimal(double dec) {
    final clampedDec = dec.clamp(0.01, 2.5);
    final logMarRaw = -math.log(clampedDec) / math.ln10;
    final logMar = (logMarRaw * 100).round() / 100.0;
    final letters = (85 - (50 * logMar)).round().clamp(0, 100);

    final ftDenom = (20.0 / clampedDec).round();
    final mDenom = (6.0 / clampedDec * 10).round() / 10.0;

    return VisualAcuity(
      decimal: (clampedDec * 100).round() / 100.0,
      logMar: logMar,
      etdrsLetters: letters,
      snellenFt: '20/$ftDenom',
      snellenM: '6/${mDenom.toStringAsFixed(mDenom % 1 == 0 ? 0 : 1)}',
    );
  }

  /// Construct from logMAR value (0.00 = 20/20, 1.00 = 20/200)
  factory VisualAcuity.fromLogMar(double logMar) {
    if (logMar >= 1.90) {
      if (logMar >= 2.85) return VisualAcuity.nlp();
      if (logMar >= 2.50) return VisualAcuity.lp();
      if (logMar >= 2.15) return VisualAcuity.hm();
      return VisualAcuity.cf();
    }

    final dec = math.pow(10, -logMar).toDouble();
    final letters = (85 - (50 * logMar)).round().clamp(0, 100);
    final ftDenom = (20.0 / dec).round();
    final mDenom = (6.0 / dec * 10).round() / 10.0;

    return VisualAcuity(
      decimal: (dec * 100).round() / 100.0,
      logMar: (logMar * 100).round() / 100.0,
      etdrsLetters: letters,
      snellenFt: '20/$ftDenom',
      snellenM: '6/${mDenom.toStringAsFixed(mDenom % 1 == 0 ? 0 : 1)}',
    );
  }

  /// Construct from ETDRS letter score (85 letters = 20/20)
  factory VisualAcuity.fromEtdrs(int letters) {
    final clampedLetters = letters.clamp(0, 100);
    final logMar = (85 - clampedLetters) / 50.0;
    return VisualAcuity.fromLogMar(logMar);
  }

  /// Construct from Snellen Foot denominator (e.g. 40 for 20/40)
  factory VisualAcuity.fromSnellenFtDenominator(int denom) {
    if (denom <= 0) return VisualAcuity.fromDecimal(1.0);
    final dec = 20.0 / denom;
    return VisualAcuity.fromDecimal(dec);
  }

  /// Low Vision: Counting Fingers (CF) ~ 1.98 logMAR (Schulze-Bonsel et al. 2006)
  factory VisualAcuity.cf() {
    return const VisualAcuity(
      decimal: 0.01,
      logMar: 1.98,
      etdrsLetters: 0,
      snellenFt: 'CF (Counting Fingers)',
      snellenM: 'CF at 1m',
      lowVision: 'Counting Fingers (CF)',
    );
  }

  /// Low Vision: Hand Motion (HM) ~ 2.28 logMAR
  factory VisualAcuity.hm() {
    return const VisualAcuity(
      decimal: 0.005,
      logMar: 2.28,
      etdrsLetters: 0,
      snellenFt: 'HM (Hand Motion)',
      snellenM: 'HM at 0.5m',
      lowVision: 'Hand Motion (HM)',
    );
  }

  /// Low Vision: Light Perception (LP) ~ 2.70 logMAR (Moussa et al. 2021 convention)
  factory VisualAcuity.lp() {
    return const VisualAcuity(
      decimal: 0.001,
      logMar: 2.70,
      etdrsLetters: 0,
      snellenFt: 'LP (Light Perception)',
      snellenM: 'LP',
      lowVision: 'Light Perception (LP)',
    );
  }

  /// Low Vision: No Light Perception (NLP) ~ 3.00 logMAR (statistical convention)
  factory VisualAcuity.nlp() {
    return const VisualAcuity(
      decimal: 0.0001,
      logMar: 3.00,
      etdrsLetters: 0,
      snellenFt: 'NLP (No Light Perception)',
      snellenM: 'NLP',
      lowVision: 'No Light Perception (NLP)',
    );
  }

  /// Returns true if visual acuity represents legal blindness (US standard: 20/200 or worse in better eye)
  bool get isLegalBlindness => logMar >= 1.00;

  /// Returns true if visual acuity meets driving standard (typically 20/40 or better)
  bool get meetsDrivingStandard => logMar <= 0.30;
}
