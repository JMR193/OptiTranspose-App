import 'package:equatable/equatable.dart';
import 'prescription.dart';
import '../entities/transposition_result.dart';

enum QuizMode {
  free,
  topicFocus,
  timedChallenge,
  stepByStep,
  multipleChoice,
  identifyError,
  clinicalScenario,
}

enum QuizDifficulty { easy, medium, hard }

/// A single quiz question
class QuizQuestion extends Equatable {
  final String id;
  final Prescription prescription;
  final Prescription correctAnswer;
  final TranspositionType transpositionType;
  final QuizMode mode;
  final QuizDifficulty difficulty;
  final List<Prescription>? choices; // for MCQ
  final String? clinicalContext; // for clinical scenario mode
  final String? errorDescription; // for identifyError mode
  final List<String> steps; // expected intermediate steps

  const QuizQuestion({
    required this.id,
    required this.prescription,
    required this.correctAnswer,
    required this.transpositionType,
    required this.mode,
    required this.difficulty,
    this.choices,
    this.clinicalContext,
    this.errorDescription,
    this.steps = const [],
  });

  @override
  List<Object?> get props => [id];
}

/// Result of a student's quiz attempt
class QuizAttempt extends Equatable {
  final String id;
  final String questionId;
  final Prescription studentAnswer;
  final Prescription correctAnswer;
  final bool isCorrect;
  final int timeTakenSeconds;
  final String? errorCategory; // E001–E008
  final DateTime attemptedAt;
  final int xpEarned;

  const QuizAttempt({
    required this.id,
    required this.questionId,
    required this.studentAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.timeTakenSeconds,
    this.errorCategory,
    required this.attemptedAt,
    required this.xpEarned,
  });

  @override
  List<Object?> get props => [id, isCorrect, attemptedAt];
}
