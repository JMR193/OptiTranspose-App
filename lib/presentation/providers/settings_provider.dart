import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppSettings {
  final ThemeMode themeMode;
  final bool useDynamicColor;
  final int reminderHour;
  final int reminderMinute;
  final String optibotPersonality;
  final bool notificationsEnabled;

  const AppSettings({
    this.themeMode = ThemeMode.light,
    this.useDynamicColor = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.optibotPersonality = 'friendly',
    this.notificationsEnabled = true,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? useDynamicColor,
    int? reminderHour,
    int? reminderMinute,
    String? optibotPersonality,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      optibotPersonality: optibotPersonality ?? this.optibotPersonality,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _boxName = 'settings';

  Box? _getBox() {
    return Hive.isBoxOpen(_boxName) ? Hive.box(_boxName) : null;
  }

  @override
  AppSettings build() {
    final box = _getBox();
    if (box == null) {
      return const AppSettings();
    }
    final themeModeIndex = (box.get('themeMode', defaultValue: 0) as num?)?.toInt() ?? 0;
    return AppSettings(
      themeMode: ThemeMode.values[themeModeIndex.clamp(0, ThemeMode.values.length - 1)],
      useDynamicColor: (box.get('useDynamicColor', defaultValue: true) as bool?) ?? true,
      reminderHour: (box.get('reminderHour', defaultValue: 9) as num?)?.toInt() ?? 9,
      reminderMinute: (box.get('reminderMinute', defaultValue: 0) as num?)?.toInt() ?? 0,
      optibotPersonality: box.get('personality', defaultValue: 'friendly')?.toString() ?? 'friendly',
      notificationsEnabled: (box.get('notifications', defaultValue: true) as bool?) ?? true,
    );
  }

  void setThemeMode(ThemeMode mode) {
    _getBox()?.put('themeMode', mode.index);
    state = state.copyWith(themeMode: mode);
  }

  void setUseDynamicColor(bool enabled) {
    _getBox()?.put('useDynamicColor', enabled);
    state = state.copyWith(useDynamicColor: enabled);
  }

  void setReminderTime(int hour, int minute) {
    final box = _getBox();
    box?.put('reminderHour', hour);
    box?.put('reminderMinute', minute);
    state = state.copyWith(reminderHour: hour, reminderMinute: minute);
  }

  void setPersonality(String personality) {
    _getBox()?.put('personality', personality);
    state = state.copyWith(optibotPersonality: personality);
  }

  void setNotifications(bool enabled) {
    _getBox()?.put('notifications', enabled);
    state = state.copyWith(notificationsEnabled: enabled);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
