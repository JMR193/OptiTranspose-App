import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/settings_provider.dart';

class OptiTransposeApp extends ConsumerWidget {
  const OptiTransposeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(appRouterProvider);

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        final effectiveLightDynamic = settings.useDynamicColor ? lightDynamic : null;
        final effectiveDarkDynamic = settings.useDynamicColor ? darkDynamic : null;

        return MaterialApp.router(
          title: 'OptiTranspose',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.createLightTheme(effectiveLightDynamic),
          darkTheme: AppTheme.createDarkTheme(effectiveDarkDynamic),
          themeMode: settings.themeMode,
          scrollBehavior: const IOSOneUIScrollBehavior(),
          routerConfig: router,
        );
      },
    );
  }
}
