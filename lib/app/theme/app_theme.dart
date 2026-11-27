import 'package:flutter/material.dart';

/// Builds the Material 3 theme. AMOLED only affects the dark theme: true-black
/// surfaces so OLED pixels switch off.
ThemeData buildTheme({
  required Brightness brightness,
  required int accent,
  bool amoled = false,
}) {
  var scheme = ColorScheme.fromSeed(
    seedColor: Color(accent),
    brightness: brightness,
  );

  final useAmoled = amoled && brightness == Brightness.dark;
  if (useAmoled) {
    scheme = scheme.copyWith(
      surface: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF0A0A0A),
      surfaceContainer: const Color(0xFF101010),
      surfaceContainerHigh: const Color(0xFF161616),
      surfaceContainerHighest: const Color(0xFF1C1C1C),
    );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: useAmoled ? Colors.black : scheme.surface,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: useAmoled ? Colors.black : null,
      indicatorColor: scheme.secondaryContainer,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: useAmoled ? Colors.black : scheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
    visualDensity: VisualDensity.standard,
  );
}
