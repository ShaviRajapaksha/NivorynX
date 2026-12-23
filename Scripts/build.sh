#!/bin/bash
# Builds dist/NivorynX.app (ad-hoc signed, not notarized).
# Use UNIVERSAL=1 for Apple silicon + Intel.
set -euo pipefail
cd "$(dirname "$0")/.."
APP=dist/NivorynX.app
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS"
if [[ "${UNIVERSAL:-0}" == 1 ]]; then
  bins=()
  for arch in arm64 x86_64; do
    triple="$arch-apple-macosx14.0"
    swift build -c release --triple "$triple"
    bins+=("$(swift build -c release --triple "$triple" --show-bin-path)/NivorynX")
  done
  lipo -create "${bins[@]}" -output "$APP/Contents/MacOS/NivorynX"
else
  swift build -c release
  cp "$(swift build -c release --show-bin-path)/NivorynX" "$APP/Contents/MacOS/"
fi
cp Resources/Info.plist "$APP/Contents/"
codesign --force --sign - "$APP"
echo "Built $APP"
