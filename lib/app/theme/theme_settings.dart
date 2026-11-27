import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/providers.dart';

/// Accent seeds offered in Settings. Stored as ARGB ints.
const accentChoices = <int>[
  0xFF6750A4, // violet
  0xFF006D77, // teal
  0xFFB3261E, // red
  0xFF2E7D32, // green
  0xFFEF6C00, // orange
  0xFF1565C0, // blue
];

@immutable
class ThemeSettings {
  const ThemeSettings({
    this.mode = ThemeMode.system,
    this.amoled = false,
    this.accent = 0xFF6750A4,
  });

  final ThemeMode mode;
  final bool amoled;
  final int accent;

  ThemeSettings copyWith({ThemeMode? mode, bool? amoled, int? accent}) =>
      ThemeSettings(
        mode: mode ?? this.mode,
        amoled: amoled ?? this.amoled,
        accent: accent ?? this.accent,
      );

  @override
  bool operator ==(Object other) =>
      other is ThemeSettings &&
      other.mode == mode &&
      other.amoled == amoled &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(mode, amoled, accent);
}

class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  static const _kMode = 'theme_mode';
  static const _kAmoled = 'theme_amoled';
  static const _kAccent = 'theme_accent';

  @override
  ThemeSettings build() {
    final p = ref.read(sharedPreferencesProvider);
    final modeName = p.getString(_kMode);
    return ThemeSettings(
      mode: ThemeMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => ThemeMode.system,
      ),
      amoled: p.getBool(_kAmoled) ?? false,
      accent: p.getInt(_kAccent) ?? accentChoices.first,
    );
  }

  Future<void> setMode(ThemeMode mode) async {
    state = state.copyWith(mode: mode);
    await ref.read(sharedPreferencesProvider).setString(_kMode, mode.name);
  }

  Future<void> setAmoled(bool value) async {
    state = state.copyWith(amoled: value);
    await ref.read(sharedPreferencesProvider).setBool(_kAmoled, value);
  }

  Future<void> setAccent(int argb) async {
    state = state.copyWith(accent: argb);
    await ref.read(sharedPreferencesProvider).setInt(_kAccent, argb);
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
  ThemeSettingsNotifier.new,
);
