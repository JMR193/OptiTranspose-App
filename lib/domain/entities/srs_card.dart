/// SM-2 Spaced Repetition card for a concept/question type
class SrsCard {
  final String id;
  final String conceptId; // e.g. 'simple_plus_cyl', 'toric', 'se'
  final String conceptTitle;
  int repetitions;
  double interval; // days
  double easeFactor; // starts at 2.5
  DateTime? dueAt;
  int totalAttempts;
  int correctAttempts;

  SrsCard({
    required this.id,
    required this.conceptId,
    required this.conceptTitle,
    this.repetitions = 0,
    this.interval = 0,
    this.easeFactor = 2.5,
    this.dueAt,
    this.totalAttempts = 0,
    this.correctAttempts = 0,
  });

  bool get isDueToday {
    if (dueAt == null) return true;
    return dueAt!.isBefore(DateTime.now().add(const Duration(hours: 1)));
  }

  double get masteryPercent {
    if (totalAttempts == 0) return 0;
    return (correctAttempts / totalAttempts * 100).clamp(0, 100);
  }
}

/// Pure Dart SM-2 Algorithm Engine
class SM2Engine {
  /// Update card based on quality score (0-5)
  /// 0-2: complete blackout / total failure
  /// 3: correct but hard
  /// 4: correct with hesitation
  /// 5: perfect recall
  static SM2Engine get instance => _instance;
  static final SM2Engine _instance = SM2Engine._();
  SM2Engine._();

  void updateCard(SrsCard card, int quality) {
    assert(quality >= 0 && quality <= 5, 'Quality must be 0–5');

    card.totalAttempts++;
    if (quality >= 3) card.correctAttempts++;

    if (quality < 3) {
      // Failed — reset repetition but keep ease factor
      card.repetitions = 0;
      card.interval = 1;
    } else {
      // Passed — progress
      switch (card.repetitions) {
        case 0:
          card.interval = 1;
          break;
        case 1:
          card.interval = 6;
          break;
        default:
          card.interval = (card.interval * card.easeFactor).roundToDouble();
      }
      card.repetitions++;

      // Update ease factor — never drop below 1.3
      card.easeFactor = (card.easeFactor +
              0.1 -
              (5 - quality) * (0.08 + (5 - quality) * 0.02))
          .clamp(1.3, 5.0);
    }

    card.dueAt = DateTime.now().add(Duration(days: card.interval.round()));
  }

  /// Convert quiz accuracy (0–1) to SM-2 quality (0–5)
  int qualityFromAccuracy({
    required bool isCorrect,
    required int timeTakenSeconds,
    required int targetSeconds,
  }) {
    if (!isCorrect) return 1; // Fail
    final speedRatio = timeTakenSeconds / targetSeconds;
    if (speedRatio <= 0.5) return 5; // Fast and correct
    if (speedRatio <= 0.75) return 4;
    if (speedRatio <= 1.0) return 3;
    return 3; // Slow but correct
  }
}

/// Pre-seeded SRS concept cards
class SrsConcepts {
  static List<SrsCard> get defaultCards => [
        SrsCard(
          id: 'srs_simple_plus',
          conceptId: 'simple_plus_cyl',
          conceptTitle: 'Simple Transposition (Plus Cylinder)',
        ),
        SrsCard(
          id: 'srs_simple_minus',
          conceptId: 'simple_minus_cyl',
          conceptTitle: 'Simple Transposition (Minus Cylinder)',
        ),
        SrsCard(
          id: 'srs_se',
          conceptId: 'spherical_equivalent',
          conceptTitle: 'Spherical Equivalent',
        ),
        SrsCard(
          id: 'srs_toric',
          conceptId: 'toric',
          conceptTitle: 'Toric Transposition',
        ),
        SrsCard(
          id: 'srs_vertex',
          conceptId: 'vertex_distance',
          conceptTitle: 'Vertex Distance Conversion',
        ),
        SrsCard(
          id: 'srs_oblique',
          conceptId: 'oblique_cylinders',
          conceptTitle: 'Oblique Crossed Cylinders',
        ),
        SrsCard(
          id: 'srs_axis_rule',
          conceptId: 'axis_90_rule',
          conceptTitle: 'The Axis ±90° Rule',
        ),
        SrsCard(
          id: 'srs_sign_flip',
          conceptId: 'sign_flip',
          conceptTitle: 'Cylinder Sign Flip',
        ),
      ];
}
