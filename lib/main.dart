import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'data/database/app_database.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for settings & database
  await Hive.initFlutter();
  await Hive.openBox('settings');
  await AppDatabase.initialize();

  // Initialize local notifications safely
  try {
    await NotificationService.instance.initialize();
  } catch (e) {
    debugPrint('Local notifications initialization deferred: $e');
  }

  runApp(
    const ProviderScope(
      child: OptiTransposeApp(),
    ),
  );
}
