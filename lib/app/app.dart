import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'constants/app_constants.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_settings.dart';

class PlayerApp extends ConsumerWidget {
  const PlayerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingsProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      routerConfig: router,
      themeMode: theme.mode,
      theme: buildTheme(brightness: Brightness.light, accent: theme.accent),
      darkTheme: buildTheme(
        brightness: Brightness.dark,
        accent: theme.accent,
        amoled: theme.amoled,
      ),
    );
  }
}
