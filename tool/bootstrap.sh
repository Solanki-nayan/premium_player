#!/usr/bin/env bash
# One-time (and idempotent) project bootstrap. Run on a machine with Flutter,
# Android Studio (SDK + NDK) and, for iOS, Xcode + CocoaPods.
#
#   tool/bootstrap.sh
set -euo pipefail
cd "$(dirname "$0")/.."

command -v flutter >/dev/null || { echo "flutter not found on PATH" >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 not found on PATH" >&2; exit 1; }

echo "== Flutter version (record this in docs/PHASE1_REPORT.md) =="
flutter --version

# 1. Generate android/ and ios/ in a temp dir and copy them in, so we never
#    overwrite the hand-written lib/, pubspec.yaml, etc.
if [ ! -d android ] || [ ! -d ios ]; then
  tmp="$(mktemp -d)"
  flutter create --project-name premium_player --org app.player \
    --platforms android,ios "$tmp/premium_player"
  [ -d android ] || cp -R "$tmp/premium_player/android" ./android
  [ -d ios ]     || cp -R "$tmp/premium_player/ios" ./ios
  [ -f .metadata ] || cp "$tmp/premium_player/.metadata" ./.metadata
  rm -rf "$tmp"
fi

# 2. Manifest + platform settings (min OS versions, Info.plist, Podfile).
cp tool/overlay/AndroidManifest.xml android/app/src/main/AndroidManifest.xml
python3 tool/patch_platforms.py

# 3. Dependencies and generated code.
(cd packages/audio_engine && flutter pub get && dart run pigeon --input pigeons/audio_api.dart || \
  echo "NOTE: pigeon codegen failed; check pigeon version/API (see docs/PHASE1_REPORT.md)")
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 4. iOS pods (macOS only).
if [ "$(uname)" = "Darwin" ] && [ -d ios ]; then
  (cd ios && pod install) || echo "NOTE: pod install failed; run it manually"
fi

echo
echo "Next: flutter analyze && flutter test && (cd packages/audio_engine && flutter test)"
echo "Then: commit pubspec.lock and tighten the 'any' constraints in pubspec.yaml."
