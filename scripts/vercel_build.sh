#!/usr/bin/env bash
set -Eeuo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.0}"
CACHE_ROOT="${XDG_CACHE_HOME:-${HOME}/.cache}/samotech-flutter"
FLUTTER_ROOT="${VERCEL_FLUTTER_ROOT:-${CACHE_ROOT}/flutter-${FLUTTER_VERSION}}"
ARCHIVE="${CACHE_ROOT}/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
SDK_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"

mkdir -p "$CACHE_ROOT"
if [[ ! -x "${FLUTTER_ROOT}/bin/flutter" ]]; then
  tmp_archive="${ARCHIVE}.tmp"
  rm -f "$tmp_archive"
  curl --fail --location --silent --show-error --retry 3 "$SDK_URL" --output "$tmp_archive"
  rm -rf "$FLUTTER_ROOT"
  mkdir -p "$FLUTTER_ROOT"
  tar -xJf "$tmp_archive" -C "$FLUTTER_ROOT" --strip-components=1
  rm -f "$tmp_archive"
fi

FLUTTER_BIN="${FLUTTER_ROOT}/bin/flutter"
DART_BIN="${FLUTTER_ROOT}/bin/dart"
# Vercel build containers may unpack the cached SDK as a different UID.
# Mark only this pinned, repository-independent SDK directory as safe.
git config --global --add safe.directory "$FLUTTER_ROOT"
"$FLUTTER_BIN" config --no-analytics
"$FLUTTER_BIN" pub get
"$DART_BIN" format --output=none --set-exit-if-changed lib test
"$FLUTTER_BIN" analyze
"$FLUTTER_BIN" test
"$FLUTTER_BIN" build web --release

for required_file in \
  build/web/index.html \
  build/web/flutter_bootstrap.js \
  build/web/main.dart.js \
  build/web/sqlite3.wasm \
  build/web/drift_worker.js \
  vercel.json; do
  test -s "$required_file" || {
    echo "Missing or empty required Vercel build file: $required_file" >&2
    exit 1
  }
done
for required_config in \
  'Cross-Origin-Opener-Policy' \
  'Cross-Origin-Embedder-Policy' \
  'Content-Type' \
  'destination' \
  '/index.html'; do
  grep -Fq "$required_config" vercel.json || {
    echo "Missing required Vercel configuration entry: $required_config" >&2
    exit 1
  }
done
printf 'VERCEL_BUILD_PASS flutter=%s tests=complete web_assets=pass vercel_config=pass\n' "$FLUTTER_VERSION"
