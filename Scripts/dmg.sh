#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -R dist/NivorynX.app "$stage/"
ln -s /Applications "$stage/Applications"
echo "Drag NivorynX into Applications. To uninstall, quit it and delete the app." > "$stage/Install.txt"
hdiutil create -volname NivorynX -srcfolder "$stage" -ov -format UDZO dist/NivorynX.dmg
