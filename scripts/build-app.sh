#!/usr/bin/env bash
# Builds a universal (arm64 + x86_64) release binary and assembles build/Lyrificator.app.
#
# Signing: uses the first "Apple Development" identity in the keychain, so the app keeps a
# stable identity across rebuilds (macOS then remembers the Spotify Automation permission).
# Falls back to ad-hoc signing. Override with SIGN_IDENTITY="<name or SHA-1>" or SIGN_IDENTITY=-.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP="build/Lyrificator.app"
BUNDLE_ID="io.github.daitam.lyrificator"
ARCHS=(--arch arm64 --arch x86_64)

if [[ -z "${SIGN_IDENTITY:-}" ]]; then
    SIGN_IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null \
        | awk '/"Apple Development/ { print $2; exit }')"
    SIGN_IDENTITY="${SIGN_IDENTITY:--}"
fi

swift build -c release "${ARCHS[@]}"
BIN="$(swift build -c release "${ARCHS[@]}" --show-bin-path)/Lyrificator"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Lyrificator"
cp Resources/Info.plist "$APP/Contents/Info.plist"

# App icon: Resources/AppIcon.png (1024x1024) -> AppIcon.icns with all standard sizes.
ICONSET="build/AppIcon.iconset"
rm -rf "$ICONSET" && mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
    sips -z $size $size Resources/AppIcon.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    sips -z $((size * 2)) $((size * 2)) Resources/AppIcon.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$ICONSET"

if [[ "$SIGN_IDENTITY" == "-" ]]; then
    echo "Signing ad-hoc"
else
    echo "Signing with identity $SIGN_IDENTITY"
fi
codesign --force --sign "$SIGN_IDENTITY" --identifier "$BUNDLE_ID" --timestamp=none "$APP"
codesign --verify --verbose "$APP"

echo "Built $ROOT/$APP ($(lipo -archs "$APP/Contents/MacOS/Lyrificator"))"
