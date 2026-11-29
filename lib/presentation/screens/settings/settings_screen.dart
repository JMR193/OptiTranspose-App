import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final reminderTime = TimeOfDay(
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(context, 'Theme & Appearance', [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App Theme Mode',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Light'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Dark'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('System'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (newSelection) {
                        notifier.setThemeMode(newSelection.first);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    settings.themeMode == ThemeMode.light
                        ? '☀️ Light Mode — crisp clinical white & deep teal'
                        : settings.themeMode == ThemeMode.dark
                            ? '🌙 Dark Mode — OLED midnight sapphire'
                            : '📱 System Default — follows device light/dark schedule',
                    style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Poppins'),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            SwitchListTile(
              title: const Text('Material You Dynamic Color', style: TextStyle(fontFamily: 'Poppins')),
              subtitle: const Text(
                'Harmonize app palette with system wallpaper (Android 12+ / One UI)',
                style: TextStyle(fontSize: 12, fontFamily: 'Poppins'),
              ),
              secondary: const Icon(Icons.palette_outlined, color: AppColors.primary),
              value: settings.useDynamicColor,
              onChanged: (val) {
                notifier.setUseDynamicColor(val);
              },
            ),
          ]),
          _section(context, 'OptiBot AI Teacher', [
            ListTile(
              leading: const Icon(Icons.psychology_outlined, color: AppColors.primary),
              title: const Text('Teaching Style', style: TextStyle(fontFamily: 'Poppins')),
              subtitle: Text(
                'Tone: ${settings.optibotPersonality.toUpperCase()}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: DropdownButton<String>(
                value: settings.optibotPersonality,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'friendly', child: Text('😊 Friendly')),
                  DropdownMenuItem(value: 'formal', child: Text('🎓 Formal')),
                  DropdownMenuItem(value: 'strict', child: Text('💪 Strict')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    notifier.setPersonality(val);
                  }
                },
              ),
            ),
          ]),
          _section(context, 'Notifications', [
            SwitchListTile(
              title: const Text('Daily Practice Reminders', style: TextStyle(fontFamily: 'Poppins')),
              secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
              value: settings.notificationsEnabled,
              onChanged: (val) {
                notifier.setNotifications(val);
              },
            ),
            if (settings.notificationsEnabled)
              ListTile(
                leading: const Icon(Icons.access_alarm_outlined, color: AppColors.primary),
                title: const Text('Reminder Time', style: TextStyle(fontFamily: 'Poppins')),
                trailing: Text(
                  reminderTime.format(context),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: reminderTime,
                  );
                  if (picked != null) {
                    notifier.setReminderTime(picked.hour, picked.minute);
                  }
                },
              ),
          ]),
          _section(context, 'Home Screen & Widgets', [
            ListTile(
              leading: const Icon(Icons.widgets_outlined, color: AppColors.primary),
              title: const Text('Mobile Home Screen Widgets', style: TextStyle(fontFamily: 'Poppins')),
              subtitle: const Text(
                'Customize iOS & Android learning streak widgets and quick launchers',
                style: TextStyle(fontSize: 12, fontFamily: 'Poppins'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/widgets'),
            ),
          ]),
          _section(context, 'About & Dedication', [
            ListTile(
              leading: const Icon(Icons.menu_book_outlined, color: AppColors.primary),
              title: const Text('Optical Cross Quick Guide', style: TextStyle(fontFamily: 'Poppins')),
              subtitle: const Text('Review visual card guide and tips', style: TextStyle(fontSize: 12, fontFamily: 'Poppins')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/quickguide'),
            ),
            const Divider(height: 1),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.12),
                    AppColors.accent.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Special Dedication',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Dedicated with heartfelt gratitude and friendship to my dear friend Datta.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.info_outline, color: AppColors.primary),
              title: Text('OptiTranspose v1.0.0', style: TextStyle(fontFamily: 'Poppins')),
              subtitle: Text(
                'AI-powered optometry learning · Fully offline\nDeveloped for optometry students worldwide',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
              ),
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.health_and_safety_outlined, color: AppColors.accent),
              title: Text('Clinical & Educational Disclaimer', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text(
                'OptiTranspose is engineered strictly as an educational study and training tool for students and practitioners. Calculations and nomograms must be independently confirmed before clinical dispensing or surgical interventions.',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: Colors.grey),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              fontFamily: 'Poppins',
              letterSpacing: 0.8,
            ),
          ),
        ),
        Card(child: Column(children: children)),
        const SizedBox(height: 8),
      ],
    );
  }
}
