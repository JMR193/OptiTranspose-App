import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/entities/student_profile.dart';
import '../domain/entities/transposition_result.dart';
import '../services/prescription_generator.dart';

/// Data payload passed to iOS WidgetKit and Android AppWidgets
class WidgetSnapshotData {
  final int streakDays;
  final bool isDailyComplete;
  final int dailyDrillsCompleted;
  final int dailyDrillsTarget;
  final int level;
  final String levelTitle;
  final int xp;
  final int nextLevelXp;
  final double levelProgress;
  final String dailyRxSphere;
  final String dailyRxCylinder;
  final String dailyRxAxis;
  final String transposedRxSphere;
  final String transposedRxCylinder;
  final String transposedRxAxis;
  final String clinicalPearlTitle;
  final String clinicalPearlText;
  final DateTime lastUpdated;

  const WidgetSnapshotData({
    required this.streakDays,
    required this.isDailyComplete,
    required this.dailyDrillsCompleted,
    required this.dailyDrillsTarget,
    required this.level,
    required this.levelTitle,
    required this.xp,
    required this.nextLevelXp,
    required this.levelProgress,
    required this.dailyRxSphere,
    required this.dailyRxCylinder,
    required this.dailyRxAxis,
    required this.transposedRxSphere,
    required this.transposedRxCylinder,
    required this.transposedRxAxis,
    required this.clinicalPearlTitle,
    required this.clinicalPearlText,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() => {
    'streakDays': streakDays,
    'isDailyComplete': isDailyComplete,
    'dailyDrillsCompleted': dailyDrillsCompleted,
    'dailyDrillsTarget': dailyDrillsTarget,
    'level': level,
    'levelTitle': levelTitle,
    'xp': xp,
    'nextLevelXp': nextLevelXp,
    'levelProgress': levelProgress,
    'dailyRxSphere': dailyRxSphere,
    'dailyRxCylinder': dailyRxCylinder,
    'dailyRxAxis': dailyRxAxis,
    'transposedRxSphere': transposedRxSphere,
    'transposedRxCylinder': transposedRxCylinder,
    'transposedRxAxis': transposedRxAxis,
    'clinicalPearlTitle': clinicalPearlTitle,
    'clinicalPearlText': clinicalPearlText,
    'lastUpdated': lastUpdated.toIso8601String(),
  };

  factory WidgetSnapshotData.fromJson(Map<String, dynamic> map) {
    return WidgetSnapshotData(
      streakDays: map['streakDays'] as int? ?? 1,
      isDailyComplete: map['isDailyComplete'] as bool? ?? false,
      dailyDrillsCompleted: map['dailyDrillsCompleted'] as int? ?? 0,
      dailyDrillsTarget: map['dailyDrillsTarget'] as int? ?? 5,
      level: map['level'] as int? ?? 1,
      levelTitle: map['levelTitle'] as String? ?? 'Lensmeter Apprentice',
      xp: map['xp'] as int? ?? 0,
      nextLevelXp: map['nextLevelXp'] as int? ?? 500,
      levelProgress: (map['levelProgress'] as num?)?.toDouble() ?? 0.0,
      dailyRxSphere: map['dailyRxSphere'] as String? ?? '+2.50',
      dailyRxCylinder: map['dailyRxCylinder'] as String? ?? '-1.50',
      dailyRxAxis: map['dailyRxAxis'] as String? ?? '90°',
      transposedRxSphere: map['transposedRxSphere'] as String? ?? '+1.00',
      transposedRxCylinder: map['transposedRxCylinder'] as String? ?? '+1.50',
      transposedRxAxis: map['transposedRxAxis'] as String? ?? '180°',
      clinicalPearlTitle: map['clinicalPearlTitle'] as String? ?? 'Hofstetter Amplitude',
      clinicalPearlText: map['clinicalPearlText'] as String? ??
          'Keep 50% accommodative amplitude in reserve for sustained near reading.',
      lastUpdated: DateTime.tryParse(map['lastUpdated'] as String? ?? '') ?? DateTime.now(),
    );
  }

  /// Default mock snapshot for previews
  factory WidgetSnapshotData.preview({
    int streak = 7,
    bool isComplete = false,
    int drillsDone = 3,
  }) {
    return WidgetSnapshotData(
      streakDays: streak,
      isDailyComplete: isComplete,
      dailyDrillsCompleted: drillsDone,
      dailyDrillsTarget: 5,
      level: 4,
      levelTitle: 'Corneal Topographer',
      xp: 3450,
      nextLevelXp: 5000,
      levelProgress: 0.69,
      dailyRxSphere: '+3.25',
      dailyRxCylinder: '-1.75',
      dailyRxAxis: '085°',
      transposedRxSphere: '+1.50',
      transposedRxCylinder: '+1.75',
      transposedRxAxis: '175°',
      clinicalPearlTitle: "Prentice's Decentration Rule",
      clinicalPearlText:
          'Δ = c × F. Plus lenses behave base-to-base; decentration shifts optical base towards displacement.',
      lastUpdated: DateTime.now(),
    );
  }
}

/// Service that keeps the Widget payload up-to-date with Hive student data
class WidgetDataService {
  static const String boxName = 'settings';
  static const String widgetKey = 'widget_snapshot_data';

  /// Recomputes widget snapshot from student profile and caches locally
  static Future<WidgetSnapshotData> syncFromProfile(StudentProfile profile, {int drillsDone = 0}) async {
    final now = DateTime.now();

    // High-yield clinical pearls rotating by day of the year
    const pearls = [
      ("Prentice's Rule", "Δ = c × F (cm × Diopters). Plus lens shifts base toward decentration; minus shifts opposite."),
      ("Hofstetter's Rule", "Expected Amplitude = 18.5 − (0.3 × Age). Patient must keep 50% in reserve for near work."),
      ("Vertex Distance", "Moving closer to cornea increases effective minus power. Contact lenses require less minus!"),
      ("Circle of Least Confusion", "Spherical Equivalent = Sph + (Cyl / 2). Focuses the CLC directly on the retina."),
      ("ANSI Z80.1 Tolerance", "Cylinder <= 0.25 D allows ±14° axis tolerance, tightening to ±2° for high astigmatism."),
      ("Pantoscopic Tilt", "Martin's formula: Tilting lens induces sphere ΔFs = F×sin²(α)/(2n) and cylinder along tilt axis."),
      ("AC/A Ratio", "Gradient AC/A = (Phoria_Lens − Baseline) / Lens Power. Normal range is 4:1 to 6:1 Δ/D."),
      ("Corneal Pachymetry", "Thinner corneas (<520 μm) cause Goldmann tonometry to underestimate true intraocular pressure."),
    ];

    final pearlIdx = now.day % pearls.length;
    final pearl = pearls[pearlIdx];

    // Generate daily Rx for transposition practice
    final rx = PrescriptionGenerator.generate(band: 1);
    final transposed = TranspositionCalculator.simple(rx).transposed!;

    final snapshot = WidgetSnapshotData(
      streakDays: profile.streakDays,
      isDailyComplete: profile.isDailyComplete,
      dailyDrillsCompleted: drillsDone,
      dailyDrillsTarget: 5,
      level: profile.levelFromXp,
      levelTitle: profile.levelName,
      xp: profile.xp,
      nextLevelXp: profile.xpForNextLevel,
      levelProgress: profile.levelProgress,
      dailyRxSphere: rx.sphere >= 0 ? '+${rx.sphere.toStringAsFixed(2)}' : rx.sphere.toStringAsFixed(2),
      dailyRxCylinder: rx.cylinder >= 0 ? '+${rx.cylinder.toStringAsFixed(2)}' : rx.cylinder.toStringAsFixed(2),
      dailyRxAxis: '${rx.axis}°',
      transposedRxSphere: transposed.sphere >= 0 ? '+${transposed.sphere.toStringAsFixed(2)}' : transposed.sphere.toStringAsFixed(2),
      transposedRxCylinder: transposed.cylinder >= 0 ? '+${transposed.cylinder.toStringAsFixed(2)}' : transposed.cylinder.toStringAsFixed(2),
      transposedRxAxis: '${transposed.axis}°',
      clinicalPearlTitle: pearl.$1,
      clinicalPearlText: pearl.$2,
      lastUpdated: now,
    );

    try {
      if (Hive.isBoxOpen(boxName)) {
        final box = Hive.box(boxName);
        await box.put(widgetKey, jsonEncode(snapshot.toJson()));
      }
    } catch (e) {
      debugPrint('WidgetDataService sync error: $e');
    }

    return snapshot;
  }

  /// Load cached snapshot or provide fresh preview data
  static WidgetSnapshotData getCachedOrPreview() {
    try {
      if (Hive.isBoxOpen(boxName)) {
        final box = Hive.box(boxName);
        final raw = box.get(widgetKey);
        if (raw != null && raw is String) {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          return WidgetSnapshotData.fromJson(map);
        }
      }
    } catch (e) {
      debugPrint('Error loading cached widget data: $e');
    }
    return WidgetSnapshotData.preview();
  }
}
