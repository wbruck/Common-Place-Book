#!/usr/bin/env bash
# Regenerate the Google Play listing graphics in store/android/.
#
# - icon-512.png: the orange app icon (same master as the launcher icons,
#   tool/icon-gen/master-orange.html), 512x512, no transparency.
# - feature-graphic.png: 1024x500 banner rendered from feature-graphic.html.
#
# Screenshots in store/android/screenshots/ are captured from a device and
# are not produced by this script.
#
# Requires: Google Chrome (headless render) + macOS `sips`.
set -euo pipefail
cd "$(dirname "$0")/../.."
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
OUT=store/android
TMP=$(mktemp -d)
mkdir -p "$OUT"

render() { # html out width height
  "$CHROME" --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --window-size="$3,$4" --screenshot="$2" "file://$PWD/$1" 2>/dev/null
}

render tool/icon-gen/master-orange.html "$TMP/icon.png" 1024 1024
sips -z 512 512 "$TMP/icon.png" --out "$OUT/icon-512.png" >/dev/null
render tool/store-gen/feature-graphic.html "$OUT/feature-graphic.png" 1024 500

rm -rf "$TMP"
echo "Regenerated $OUT/icon-512.png and $OUT/feature-graphic.png."
