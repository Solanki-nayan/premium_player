# Phase 1 report: foundation

Status: **code written, not yet built or run.** The authoring environment had no
Flutter SDK, Android SDK or Xcode, so nothing here has been compiled, analysed
or tested. First step on your machine is `tool/bootstrap.sh`, then
`flutter analyze` and `flutter test`; expect to fix a few small compile errors.

## Decisions applied (defaults)

1. Native-owned playback (Media3 + AVAudioEngine) with shared C++ DSP core; option B default, C fallback.
2. Phase 0 spikes still to be run before Phase 3/4 commit to the engine (not done).
3. LGPL/MPL native libs acceptable (TagLib, SoundTouch); no GPL (Rubber Band).
4. Cut order if scope tightens: 16D motion, then Android Auto, then widgets.
5. Minimum OS: Android 8.0 (API 26), iOS 15.0 (applied by `tool/patch_platforms.py`).
6. iOS import: copy-into-app + document picker primary, MPMediaLibrary secondary.

## Files created

- `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `README.md`
- `lib/main.dart`, `lib/app/{app.dart, constants/, router/, theme/}`
- `lib/core/database/app_database.dart` (Drift: artists, albums, genres, songs, song_genres, library_roots, favorites, playlists, playlist_entries, settings)
- `lib/core/permissions/media_permission_service.dart`, `lib/core/storage/providers.dart`
- `lib/features/{home,library,playlists,audio_effects,settings}/presentation/*`, `lib/shared/widgets/phase_placeholder.dart`
- `packages/audio_engine` (interface, models, `FakeAudioEngine`, Pigeon definition, tests)
- `tool/{bootstrap.sh, patch_platforms.py, check_no_internet.sh, overlay/AndroidManifest.xml}`
- `.github/workflows/ci.yml`
- placeholders: `native/dsp_core`, `packages/audio_engine_{android,ios}`

## Working as designed (once it builds)

- 5-tab shell (Home, Library, Playlists, Effects, Settings) with GoRouter.
- Theme: light/dark/system, AMOLED black, six accents, persisted in SharedPreferences.
- Library tab shows a specific state for granted / denied / permanently denied / restricted.
- Drift schema v1 with unique `(source_kind, source_uri)`, cascading deletes, `PRAGMA foreign_keys = ON`.
- `AudioEngine` interface with capabilities-gating; fake engine with queue-index bookkeeping.
- CI: analyze, test, release APK build, merged-manifest INTERNET check, iOS no-codesign build.

## Not done / known limitations

- **Nothing compiled or run.** Generated files (`app_database.g.dart`, Pigeon output) do not exist until bootstrap runs `build_runner` and `pigeon`.
- **Versions unpinned.** `pubspec.yaml` uses `any` because pub.dev could not be checked here. After bootstrap: record `flutter --version` below, commit `pubspec.lock`, replace `any` with caret ranges, and check each package's maintenance and Android/iOS support (required by the brief).
- **Pigeon:** `List<QueueItemMsg>` (non-null generics) needs a recent pigeon; if codegen errors, use `List<QueueItemMsg?>`.
- **Permissions:** `Permission.audio` + `Permission.storage` "either granted" logic is unverified on real API 26-32 and 33+ devices. The Podfile macro `PERMISSION_MEDIA_LIBRARY=1` is patched in; confirm the iOS prompt appears.
- **Android debug/profile manifests** add INTERNET for tooling. Only the release merged manifest is checked, by design. The merged-manifest path varies by AGP version, so the script searches for it.
- `flutter test` for the Drift tests needs a host `libsqlite3` (present on `ubuntu-latest`).
- Not started: scanners, playback services, DSP, any native code, widgets, Android Auto, CarPlay (out of scope), app icon/branding, signing, store listing.
- Legal review of TagLib/SoundTouch licences is still open before Phase 2 locks dependencies.

## Flutter version used

_Fill in after running `flutter --version`:_ ______

## Suggested next step

Run bootstrap and fix any build errors, then decide on Phase 0 spikes (a minimal Media3 + JNI DSP processor and AVAudioEngine + AUv3 EQ playing in the background on real devices) before Phase 2/3.
