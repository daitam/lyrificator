#!/usr/bin/env bash
# Builds the app, then packages it as build/Lyrificator-<version>.dmg with a
# drag-to-Applications layout and first-launch instructions, and writes a SHA-256 checksum.
#
# Public builds are ad-hoc signed (an Apple Development certificate is for development only
# and would expose its owner's name). Override with SIGN_IDENTITY="<identity>" if needed.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SIGN_IDENTITY="${SIGN_IDENTITY:--}" "$ROOT/scripts/build-app.sh"

APP="build/Lyrificator.app"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)"
DMG="build/Lyrificator-$VERSION.dmg"
STAGING="build/dmg-staging"

rm -rf "$STAGING" "$DMG"
mkdir -p "$STAGING"
cp -R "$APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"
cp Resources/DMG-ReadMe.txt "$STAGING/Read Me First.txt"

hdiutil create -volname "Lyrificator $VERSION" -srcfolder "$STAGING" \
    -fs HFS+ -format UDZO -imagekey zlib-level=9 -ov "$DMG" >/dev/null
rm -rf "$STAGING"

hdiutil verify "$DMG" >/dev/null
(cd build && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")

echo "Built $ROOT/$DMG ($(du -h "$DMG" | cut -f1 | xargs))"
echo "SHA-256: $(cut -d' ' -f1 "$DMG.sha256")"
