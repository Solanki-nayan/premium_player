#!/usr/bin/env python3
"""Idempotently apply Phase 1 platform configuration to the generated
android/ and ios/ folders (created by tool/bootstrap.sh).

- Android: minSdk 26
- iOS: deployment target 15.0, Info.plist keys, permission_handler macro
"""
import plistlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MIN_ANDROID = 26
COMPILE_SDK = 37  # newest androidx/plugins require it; does not affect which devices can install
MIN_IOS = "15.0"


def patch_gradle() -> None:
    found = False
    for name in ("build.gradle.kts", "build.gradle"):
        p = ROOT / "android/app" / name
        if not p.exists():
            continue
        found = True
        s = p.read_text()
        new = re.sub(r"minSdk(Version)?\s*=?\s*flutter\.minSdkVersion",
                     lambda m: f"minSdk{m.group(1) or ''} = {MIN_ANDROID}"
                     if name.endswith(".kts") else f"minSdkVersion {MIN_ANDROID}",
                     s)
        if new == s and f"{MIN_ANDROID}" not in s:
            print(f"WARNING: could not set minSdk in {p}; set it to {MIN_ANDROID} by hand",
                  file=sys.stderr)
        new = re.sub(r"compileSdk(Version)?\s*=?\s*flutter\.compileSdkVersion",
                     lambda m: f"compileSdk = {COMPILE_SDK}"
                     if name.endswith(".kts") else f"compileSdkVersion {COMPILE_SDK}",
                     new)
        p.write_text(new)
        print(f"patched {p.relative_to(ROOT)}")
    if not found:
        print("WARNING: android/app/build.gradle(.kts) not found", file=sys.stderr)


def patch_ios() -> None:
    plist_path = ROOT / "ios/Runner/Info.plist"
    with plist_path.open("rb") as f:
        plist = plistlib.load(f)
    plist["CFBundleDisplayName"] = "Premium Player"
    plist["UIBackgroundModes"] = ["audio"]
    plist["UIFileSharingEnabled"] = True
    plist["LSSupportsOpeningDocumentsInPlace"] = True
    plist["NSAppleMusicUsageDescription"] = (
        "Premium Player reads the music stored on this device so you can play "
        "it. Nothing leaves your device."
    )
    # No network: make sure no ATS exception sneaks in.
    plist.pop("NSAppTransportSecurity", None)
    with plist_path.open("wb") as f:
        plistlib.dump(plist, f)
    print(f"patched {plist_path.relative_to(ROOT)}")

    pbx = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
    if pbx.exists():
        s = pbx.read_text()
        s = re.sub(r"IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;",
                   f"IPHONEOS_DEPLOYMENT_TARGET = {MIN_IOS};", s)
        pbx.write_text(s)
        print(f"patched {pbx.relative_to(ROOT)}")

    podfile = ROOT / "ios/Podfile"
    if podfile.exists():
        s = podfile.read_text()
        s = re.sub(r"^#?\s*platform :ios, '[0-9.]+'", f"platform :ios, '{MIN_IOS}'",
                   s, flags=re.M)
        macro = "PERMISSION_MEDIA_LIBRARY=1"
        if macro not in s:
            needle = "flutter_additional_ios_build_settings(target)"
            block = (
                needle + "\n"
                "    target.build_configurations.each do |config|\n"
                "      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= "
                "['$(inherited)']\n"
                f"      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << '{macro}'\n"
                "    end"
            )
            if needle in s:
                s = s.replace(needle, block, 1)
            else:
                print("WARNING: Podfile post_install hook not found; add "
                      f"{macro} to GCC_PREPROCESSOR_DEFINITIONS by hand "
                      "(permission_handler requirement)", file=sys.stderr)
        podfile.write_text(s)
        print(f"patched {podfile.relative_to(ROOT)}")


if __name__ == "__main__":
    patch_gradle()
    patch_ios()
