#!/usr/bin/env bash
# Builds the Flutter app for the web and places it in public/app, where
# Next.js serves it at /app next to the /api/coach route.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root/mobile"

flutter pub get
dart run tool/merge_arb.dart --check
flutter build web --release \
  --base-href /app/ \
  --no-web-resources-cdn \
  --web-content-hash \
  --no-source-maps

rm -rf "$root/public/app"
mkdir -p "$root/public"
cp -R build/web "$root/public/app"
cd "$root/public/app"
# The build targets dart2js + CanvasKit only, so the Wasm renderers, debug
# symbols and the deprecated service worker are never loaded.
rm -f .last_build_id flutter.js.map flutter_service_worker.js
rm -f canvaskit/skwasm* canvaskit/wimp*
find canvaskit -name '*.symbols' -delete
# Chrome and paragraph variants are extra WebAssembly binaries the review
# cannot read. Every browser uses the single CanvasKit build instead.
rm -rf canvaskit/chromium canvaskit/webparagraph
find . -name '*.js' -print0 | xargs -0 sed -i \
  -e 's|chromium/canvaskit.js|canvaskit.js|g' \
  -e 's|webparagraph/canvaskit.js|canvaskit.js|g'
# record_web loads its AudioWorklet by a fixed, unhashed asset path.
worklet_dir=assets/packages/record_web/assets/js
hashed_worklet="$(find "$worklet_dir" -name 'record.worklet.*.js' | head -n 1)"
if [[ ! -f "$worklet_dir/record.worklet.js" ]]; then
  if [[ -z "$hashed_worklet" ]]; then
    echo "record_web worklet missing from the build" >&2
    exit 1
  fi
  cp "$hashed_worklet" "$worklet_dir/record.worklet.js"
fi
echo "Flutter web build copied to public/app ($(du -sh "$root/public/app" | cut -f1))."
