import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:premium_player/app/app.dart';
import 'package:premium_player/app/theme/theme_settings.dart';
import 'package:premium_player/core/permissions/media_permission_service.dart';
import 'package:premium_player/core/storage/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePermissions implements MediaPermissionService {
  _FakePermissions(this.current);
  MediaAccess current;
  int requests = 0;

  @override
  Future<MediaAccess> status() async => current;

  @override
  Future<MediaAccess> request() async {
    requests++;
    current = MediaAccess.granted;
    return current;
  }

  @override
  Future<bool> openSystemSettings() async => true;
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  MediaAccess access = MediaAccess.denied,
  Map<String, Object> prefs = const {},
  _FakePermissions? perms,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    mediaPermissionServiceProvider
        .overrideWithValue(perms ?? _FakePermissions(access)),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PlayerApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('boots into Home with five tabs', (tester) async {
    await pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final l in ['Home', 'Library', 'Playlists', 'Effects', 'Settings']) {
      expect(find.text(l), findsWidgets);
    }
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('Library shows permission prompt, then granted state',
      (tester) async {
    final perms = _FakePermissions(MediaAccess.denied);
    await pumpApp(tester, perms: perms);
    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    expect(find.text('Allow access'), findsOneWidget);

    await tester.tap(find.text('Allow access'));
    await tester.pumpAndSettle();
    expect(perms.requests, 1);
    expect(find.textContaining('Music access granted'), findsOneWidget);
  });

  testWidgets('Library offers system settings when permanently denied',
      (tester) async {
    await pumpApp(tester, access: MediaAccess.permanentlyDenied);
    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('theme choices persist to SharedPreferences', (tester) async {
    final c = await pumpApp(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final s = c.read(themeSettingsProvider);
    expect(s.mode, ThemeMode.dark);
    expect(s.amoled, isTrue);

    final sp = c.read(sharedPreferencesProvider);
    expect(sp.getString('theme_mode'), 'dark');
    expect(sp.getBool('theme_amoled'), isTrue);
  });

  testWidgets('stored theme settings are restored on launch', (tester) async {
    final c = await pumpApp(tester, prefs: {
      'theme_mode': 'light',
      'theme_amoled': true,
      'theme_accent': 0xFF006D77,
    });
    final s = c.read(themeSettingsProvider);
    expect(s.mode, ThemeMode.light);
    expect(s.amoled, isTrue);
    expect(s.accent, 0xFF006D77);
  });
}
