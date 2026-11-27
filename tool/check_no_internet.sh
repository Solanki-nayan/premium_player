#!/usr/bin/env bash
# Fails if the INTERNET (or ACCESS_NETWORK_STATE-adjacent network) permission
# is present in the RELEASE merged Android manifest, or declared in the main
# source manifest. Flutter's debug/profile manifests add INTERNET for tooling;
# those are intentionally ignored here because they never ship.
#
# Usage: tool/check_no_internet.sh            # after `flutter build apk --release`
#        tool/check_no_internet.sh --source   # source manifest only (no build)
set -euo pipefail
cd "$(dirname "$0")/.."

# Match only a real permission entry (android:name="..."), never comments
# that merely mention the permission.
FORBIDDEN='android:name="android.permission.INTERNET"'
fail=0

main_manifest="android/app/src/main/AndroidManifest.xml"
if [ ! -f "$main_manifest" ]; then
  echo "ERROR: $main_manifest not found. Run tool/bootstrap.sh first." >&2
  exit 2
fi
if grep -q "$FORBIDDEN" "$main_manifest"; then
  echo "FAIL: $FORBIDDEN declared in $main_manifest" >&2
  fail=1
fi

if [ "${1:-}" != "--source" ]; then
  # Path differs between AGP versions, so search for it.
  merged=$(find build/app/intermediates -path '*merged_manifest*' -ipath '*release*' \
            -name AndroidManifest.xml 2>/dev/null | head -n 20 || true)
  if [ -z "$merged" ]; then
    echo "ERROR: no release merged manifest found under build/app/intermediates." >&2
    echo "       Run 'flutter build apk --release' first." >&2
    exit 2
  fi
  while IFS= read -r f; do
    if grep -q "$FORBIDDEN" "$f"; then
      echo "FAIL: $FORBIDDEN present in merged release manifest: $f" >&2
      echo "      A dependency is adding it. Find it with:" >&2
      echo "      (cd android && ./gradlew :app:dependencies --configuration releaseRuntimeClasspath)" >&2
      fail=1
    else
      echo "ok: $f"
    fi
  done <<< "$merged"
fi

if [ "$fail" -ne 0 ]; then exit 1; fi
echo "PASS: no INTERNET permission in release manifest."
