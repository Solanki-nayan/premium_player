# Premium Player

Offline music player for Android and iOS. Flutter UI, native-owned playback
(Media3 / AVAudioEngine), shared C++ DSP core. See the architecture document
for the full design; `docs/PHASE1_REPORT.md` for current status.

## Setup

Requirements: Flutter (stable), Android Studio with SDK + NDK, Xcode and
CocoaPods for iOS, Python 3.

```bash
tool/bootstrap.sh          # generates android/ + ios/, applies config, codegen
flutter analyze
flutter test
(cd packages/audio_engine && flutter test)
```

Release privacy check (no INTERNET permission):

```bash
flutter build apk --release
tool/check_no_internet.sh
```

## Layout

```
lib/app        entry, router, theme          lib/core      db, permissions, storage
lib/features   one folder per feature        lib/shared    reusable widgets
packages/audio_engine          Dart interface, fake engine, Pigeon definitions
packages/audio_engine_android  (Phase 3+)    packages/audio_engine_ios  (Phase 3+)
native/dsp_core                (Phase 4+)    tool/  bootstrap, platform patch, CI checks
```
