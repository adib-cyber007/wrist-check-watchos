#!/bin/bash
# Build a watch-only app for an arm64_32 device. No account or profile is needed here.
set -euo pipefail
cd "$(dirname "$0")"
sdk="$(xcrun --sdk watchos --show-sdk-path)"
out="$(mktemp -d)"
app="$out/Payload/WristCheck.app"
mkdir -p "$app"
xcrun --sdk watchos swiftc -parse-as-library -O -module-name WristCheck \
    -target arm64_32-apple-watchos10.0 -sdk "$sdk" \
    WristCheck.swift -o "$app/WristCheck"
xcrun lipo "$app/WristCheck" -verify_arch arm64_32
xcrun vtool -show-build "$app/WristCheck" | grep -iE 'platform[[:space:]]+WATCHOS[[:space:]]*$'
python3 - "$app" "$(xcrun --sdk watchos --show-sdk-version)" <<'PY'
import pathlib
import plistlib
import sys

app = pathlib.Path(sys.argv[1])
metadata = {
    "CFBundleDisplayName": "Wrist Check",
    "CFBundleName": "WristCheck",
    "CFBundleDevelopmentRegion": "en",
    "CFBundleExecutable": "WristCheck",
    "CFBundleIdentifier": "dev.wristcheck.taptest",
    "CFBundlePackageType": "APPL",
    "CFBundleInfoDictionaryVersion": "6.0",
    "CFBundleShortVersionString": "1.0",
    "CFBundleVersion": "1",
    "CFBundleSupportedPlatforms": ["WatchOS"],
    "DTPlatformName": "watchos",
    "DTSDKName": "watchos" + sys.argv[2],
    "MinimumOSVersion": "10.0",
    "UIDeviceFamily": [4],
    "WKApplication": True,
    "WKWatchOnly": True,
}
(app / "Info.plist").write_bytes(plistlib.dumps(metadata))
PY
plutil -lint "$app/Info.plist"
dest="$PWD/WristCheck-unsigned.ipa"
(cd "$out" && /usr/bin/zip -q -X -r WristCheck-unsigned.ipa Payload)
cp "$out/WristCheck-unsigned.ipa" "$dest"
shasum -a 256 "$dest"
