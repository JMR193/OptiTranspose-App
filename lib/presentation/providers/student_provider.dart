import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/database/app_database.dart';

class StudentProfile {
  final String id;
  final String name;
  final int difficultyBand;
  final String personality;
  final int xp;
  final int streak;
  final String lastActiveDate;
  final int totalAttempted;
  final int totalCorrect;
  final List<String> badges;

  const StudentProfile({
    this.id = 'current_student',
    this.name = 'Optometry Student',
    this.difficultyBand = 1,
    this.personality = 'friendly',
    this.xp = 0,
    this.streak = 0,
    this.lastActiveDate = '',
    this.totalAttempted = 0,
    this.totalCorrect = 0,
    this.badges = const [],
  });

  StudentProfile copyWith({
    String? id,
    String? name,
    int? difficultyBand,
    String? personality,
    int? xp,
    int? streak,
    String? lastActiveDate,
    int? totalAttempted,
    int? totalCorrect,
    List<String>? badges,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      difficultyBand: difficultyBand ?? this.difficultyBand,
      personality: personality ?? this.personality,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      totalAttempted: totalAttempted ?? this.totalAttempted,
      totalCorrect: totalCorrect ?? this.totalCorrect,
      badges: badges ?? this.badges,
    );
  }

  int get level {
    if (xp < 300) return 1;
    if (xp < 800) return 2;
    if (xp < 1600) return 3;
    if (xp < 3000) return 4;
    return 5;
  }

  String get levelTitle {
    switch (level) {
      case 1:
        return 'Novice Optometrist';
      case 2:
        return 'Refractionist';
      case 3:
        return 'Optical Intern';
      case 4:
        return 'Clinical Resident';
      default:
        return 'Master Optometrist';
    }
  }

  int get nextLevelXp {
    switch (level) {
      case 1:
        return 300;
      case 2:
        return 800;
      case 3:
        return 1600;
      case 4:
        return 3000;
      default:
        return 5000;
    }
  }

  int get currentLevelBaseXp {
    switch (level) {
      case 1:
        return 0;
      case 2:
        return 300;
      case 3:
        return 800;
      case 4:
        return 1600;
      default:
        return 3000;
    }
  }

  double get levelProgress {
    final range = nextLevelXp - currentLevelBaseXp;
    if (range <= 0) return 1.0;
    final progress = (xp - currentLevelBaseXp) / range;
    return progress.clamp(0.0, 1.0);
  }

  double get accuracyRate {
    if (totalAttempted == 0) return 1.0;
    return (totalCorrect / totalAttempted).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'difficultyBand': difficultyBand,
      'personality': personality,
      'xp': xp,
      'streak': streak,
      'lastActiveDate': lastActiveDate,
      'totalAttempted': totalAttempted,
      'totalCorrect': totalCorrect,
      'badges': badges,
    };
  }

  factory StudentProfile.fromMap(Map<String, dynamic> map) {
    return StudentProfile(
      id: map['id'] ?? 'current_student',
      name: map['name'] ?? 'Optometry Student',
      difficultyBand: map['difficultyBand'] ?? 1,
      personality: map['personality'] ?? 'friendly',
      xp: map['xp'] ?? 0,
      streak: map['streak'] ?? 0,
      lastActiveDate: map['lastActiveDate'] ?? '',
      totalAttempted: map['totalAttempted'] ?? 0,
      totalCorrect: map['totalCorrect'] ?? 0,
      badges: List<String>.from(map['badges'] ?? []),
    );
  }
}

class StudentNotifier extends Notifier<StudentProfile> {
  static const String _boxName = 'student';
  static const String _studentKey = 'current_student';

  @override
  StudentProfile build() {
    if (!Hive.isBoxOpen(_boxName)) {
      return const StudentProfile();
    }
    final box = Hive.box(_boxName);
    final raw = box.get(_studentKey);
    if (raw == null) {
      return const StudentProfile();
    }
    return StudentProfile.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  void updateName(String name) {
    state = state.copyWith(name: name);
    _save();
  }

  void updateDifficulty(int band) {
    state = state.copyWith(difficultyBand: band);
    _save();
  }

  void recordAttempt({
    required bool isCorrect,
    required int xpReward,
    String? topic,
    String? mode,
  }) {
    final now = DateTime.now();
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    int updatedStreak = state.streak;
    if (state.lastActiveDate.isNotEmpty) {
      final last = DateTime.tryParse(state.lastActiveDate);
      if (last != null) {
        final lastUtc = DateTime.utc(last.year, last.month, last.day);
        final diffDays = todayUtc.difference(lastUtc).inDays;
        if (diffDays == 1) {
          updatedStreak = (updatedStreak <= 0) ? 1 : updatedStreak + 1;
        } else if (diffDays > 1) {
          updatedStreak = 1;
        } else if (diffDays == 0 && updatedStreak <= 0) {
          updatedStreak = 1;
        }
      }
    } else {
      updatedStreak = 1;
    }

    final newAttempted = state.totalAttempted + 1;
    final newCorrect = isCorrect ? state.totalCorrect + 1 : state.totalCorrect;
    final newXp = state.xp + xpReward;

    final earnedBadges = List<String>.from(state.badges);
    if (!earnedBadges.contains('first_rx')) earnedBadges.add('first_rx');
    if (updatedStreak >= 3 && !earnedBadges.contains('streak_3')) earnedBadges.add('streak_3');
    if (updatedStreak >= 7 && !earnedBadges.contains('streak_7')) earnedBadges.add('streak_7');
    if (newCorrect >= 10 && !earnedBadges.contains('ten_correct')) earnedBadges.add('ten_correct');
    if (newXp >= 1000 && !earnedBadges.contains('xp_1000')) earnedBadges.add('xp_1000');
    if (topic == 'toric' && isCorrect && !earnedBadges.contains('toric_tamer')) {
      earnedBadges.add('toric_tamer');
    }
    if (topic == 'prentice' && isCorrect && !earnedBadges.contains('prism_pro')) {
      earnedBadges.add('prism_pro');
    }
    if (topic == 'ansi' && isCorrect && !earnedBadges.contains('inspector')) {
      earnedBadges.add('inspector');
    }

    state = state.copyWith(
      xp: newXp,
      streak: updatedStreak,
      lastActiveDate: today,
      totalAttempted: newAttempted,
      totalCorrect: newCorrect,
      badges: earnedBadges,
    );

    _save();

    // Also record history entry in Hive
    ref.read(appDatabaseProvider).addHistory({
      'id': 'hist_${now.millisecondsSinceEpoch}',
      'studentId': state.id,
      'isCorrect': isCorrect,
      'xpEarned': xpReward,
      'topic': topic ?? 'simple',
      'mode': mode ?? 'quiz',
      'attemptedAt': now.toIso8601String(),
    });
  }

  void _save() {
    if (Hive.isBoxOpen(_boxName)) {
      Hive.box(_boxName).put(_studentKey, state.toMap());
    }
  }
}

final studentProvider = NotifierProvider<StudentNotifier, StudentProfile>(StudentNotifier.new);
