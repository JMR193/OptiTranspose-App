import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Hive-backed database replacement for Drift.
/// All data is stored in Hive boxes — no code generation needed.
class AppDatabase {
  static const String _studentBox = 'student';
  static const String _historyBox = 'history';
  static const String _srsBox = 'srs';

  /// Must be called once before use (in main.dart).
  static Future<void> initialize() async {
    await Hive.openBox(_studentBox);
    await Hive.openBox(_historyBox);
    await Hive.openBox(_srsBox);
  }

  Box _getBox(String name) {
    if (!Hive.isBoxOpen(name)) {
      throw StateError('Hive box "$name" is not open. Call AppDatabase.initialize() first.');
    }
    return Hive.box(name);
  }

  Box get _students => _getBox(_studentBox);
  Box get _history => _getBox(_historyBox);
  Box get _srs => _getBox(_srsBox);

  // ─── Student ─────────────────────────────────────────────

  Map<String, dynamic>? getStudent(String id) {
    if (!Hive.isBoxOpen(_studentBox)) return null;
    final raw = _students.get(id);
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw as Map);
  }

  Future<void> upsertStudent(Map<String, dynamic> data) async {
    if (!Hive.isBoxOpen(_studentBox)) return;
    await _students.put(data['id'], data);
  }

  // ─── History ─────────────────────────────────────────────

  List<Map<String, dynamic>> getHistory({String? studentId, int? limit}) {
    if (!Hive.isBoxOpen(_historyBox)) return [];
    var entries = _history.values
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (studentId != null) {
      entries = entries.where((e) => e['studentId'] == studentId).toList();
    }
    entries.sort((a, b) {
      final aDate = a['attemptedAt'] ?? '';
      final bDate = b['attemptedAt'] ?? '';
      return bDate.toString().compareTo(aDate.toString());
    });
    if (limit != null) {
      entries = entries.take(limit).toList();
    }
    return entries;
  }

  Future<void> addHistory(Map<String, dynamic> entry) async {
    if (!Hive.isBoxOpen(_historyBox)) return;
    await _history.put(entry['id'], entry);
  }

  int getHistoryCount({String? studentId, bool? correctOnly}) {
    if (!Hive.isBoxOpen(_historyBox)) return 0;
    var entries = _history.values
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e));
    if (studentId != null) {
      entries = entries.where((e) => e['studentId'] == studentId);
    }
    if (correctOnly == true) {
      entries = entries.where((e) => e['isCorrect'] == true);
    }
    return entries.length;
  }

  // ─── SRS Cards ───────────────────────────────────────────

  List<Map<String, dynamic>> getDueCards(String studentId) {
    if (!Hive.isBoxOpen(_srsBox)) return [];
    final now = DateTime.now();
    return _srs.values
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((e) => e['studentId'] == studentId)
        .where((e) {
          final dueRaw = e['dueAt'];
          if (dueRaw == null) return true;
          final dueDate = DateTime.tryParse(dueRaw.toString());
          return dueDate == null || dueDate.isBefore(now) || dueDate.isAtSameMomentAs(now);
        })
        .toList();
  }

  Future<void> upsertSrsCard(Map<String, dynamic> card) async {
    if (!Hive.isBoxOpen(_srsBox)) return;
    await _srs.put(card['id'], card);
  }

  List<Map<String, dynamic>> getAllSrsCards(String studentId) {
    if (!Hive.isBoxOpen(_srsBox)) return [];
    return _srs.values
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((e) => e['studentId'] == studentId)
        .toList();
  }
}

/// Provider for the Hive-backed database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});
