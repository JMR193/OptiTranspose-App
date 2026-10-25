import 'package:equatable/equatable.dart';

/// A student's user profile stored locally
class StudentProfile extends Equatable {
  final String id;
  final String name;
  final int difficultyBand; // 1–5
  final int xp;
  final int level;
  final int streakDays;
  final DateTime? lastActiveDate;
  final DateTime createdAt;
  final String optibotPersonality; // 'friendly' | 'formal' | 'strict'

  const StudentProfile({
    required this.id,
    required this.name,
    this.difficultyBand = 1,
    this.xp = 0,
    this.level = 1,
    this.streakDays = 0,
    this.lastActiveDate,
    required this.createdAt,
    this.optibotPersonality = 'friendly',
  });

  int get levelFromXp {
    if (xp < 500) return 1;
    if (xp < 1500) return 2;
    if (xp < 3000) return 3;
    if (xp < 5000) return 4;
    if (xp < 8000) return 5;
    if (xp < 12000) return 6;
    if (xp < 17000) return 7;
    if (xp < 23000) return 8;
    if (xp < 30000) return 9;
    return 10 + ((xp - 30000) ~/ 8000);
  }

  String get levelName {
    final l = levelFromXp;
    if (l <= 5) return 'Student';
    if (l <= 15) return 'Intern';
    if (l <= 25) return 'Junior Optometrist';
    if (l <= 35) return 'Clinical Optometrist';
    if (l <= 45) return 'Senior Practitioner';
    return 'Master Optometrist';
  }

  int get xpForNextLevel {
    final thresholds = [500, 1500, 3000, 5000, 8000, 12000, 17000, 23000, 30000];
    final l = levelFromXp - 1;
    if (l < thresholds.length) return thresholds[l];
    return xp + 8000;
  }

  double get levelProgress {
    final current = xp;
    final needed = xpForNextLevel;
    return (current / needed).clamp(0.0, 1.0);
  }

  bool get isDailyComplete {
    if (lastActiveDate == null) return false;
    final today = DateTime.now();
    final last = lastActiveDate!;
    return last.year == today.year && last.month == today.month && last.day == today.day;
  }

  StudentProfile copyWith({
    String? name,
    int? difficultyBand,
    int? xp,
    int? level,
    int? streakDays,
    DateTime? lastActiveDate,
    String? optibotPersonality,
  }) {
    return StudentProfile(
      id: id,
      name: name ?? this.name,
      difficultyBand: difficultyBand ?? this.difficultyBand,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      createdAt: createdAt,
      optibotPersonality: optibotPersonality ?? this.optibotPersonality,
    );
  }

  @override
  List<Object?> get props => [id, xp, streakDays, difficultyBand];
}

/// Gamification: XP rewards
class XpRewards {
  static const int correctEasy = 10;
  static const int correctMedium = 20;
  static const int correctHard = 35;
  static const int correctStepByStep = 15; // per step
  static const int dailySessionBonus = 50;
  static const int perfectSession = 100;
  static const int streak7 = 200;
  static const int streak30 = 500;
  static const int streak100 = 1500;
  static const int clinicalCaseComplete = 100;
  static const int perfectTimedChallenge = 300;
}
