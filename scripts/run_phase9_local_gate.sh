#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
export PATH="/home/ubuntu/flutter/bin:/home/ubuntu/Android/Sdk/platform-tools:/home/ubuntu/Android/Sdk/cmdline-tools/latest/bin:$PATH"
export ANDROID_SDK_ROOT=/home/ubuntu/Android/Sdk
export ANDROID_HOME=/home/ubuntu/Android/Sdk
export CHROME_EXECUTABLE=/usr/bin/chromium

log="build/phase9-local-gate.log"
: > "$log"
run() {
  echo "\$ $*" | tee -a "$log"
  "$@" 2>&1 | tee -a "$log"
}

run /home/ubuntu/flutter/bin/dart format --output=none --set-exit-if-changed lib test
run /home/ubuntu/flutter/bin/flutter analyze
run /home/ubuntu/flutter/bin/flutter test
run /home/ubuntu/flutter/bin/flutter build web --release
test -s build/web/flutter_bootstrap.js
echo 'WEB_BOOTSTRAP_NONEMPTY' | tee -a "$log"
rm -rf build/linux/x64/release build/phase9-linux-stage
unset CMAKE_INSTALL_PREFIX
DESTDIR="$PWD/build/phase9-linux-stage" run /home/ubuntu/flutter/bin/flutter build linux --release
run /home/ubuntu/flutter/bin/flutter build apk --release

run python3 scripts/validate_phase9_workflows.py
run python3 scripts/validate_repository_automation.py
run bash -n scripts/validate_artifacts.sh
run python3 scripts/validate_badges.py
run python3 scripts/validate_phase9_licenses.py
run jq empty MIGRATION_STATUS.json
run jq empty AI_TEAM_STATUS.json
run jq empty docs/evidence/EVIDENCE_MANIFEST.json
run jq empty docs/evidence/RELEASE_MANIFEST.json
manifest_commit="$(jq -r '.commit' docs/evidence/RELEASE_MANIFEST.json)"
run python3 scripts/validate_release_manifest.py docs/evidence/RELEASE_MANIFEST.json --version 0.1.5 --commit "$manifest_commit"

test -s LICENSE
test -s THIRD_PARTY_NOTICES.md
test -s build/web/vendor/hlsjs-LICENSE
echo 'LICENSE_NOTICES_PRESENT' | tee -a "$log"
if git diff --quiet -- docs/FINAL_AUDIT_REPORT.md; then
  echo 'PROTECTED_FINAL_AUDIT_UNCHANGED' | tee -a "$log"
else
  echo 'PROTECTED_FINAL_AUDIT_CHANGED' | tee -a "$log"
  exit 1
fi

# Boundary scans: no UI URL-prefix protocol branching and no prohibited proxy/relay symbols in production source.
if git grep -nE "startsWith\\([[:space:]]*[\\\"'](http|https|rtsp|rtmp|udp|srt)" -- lib; then
  echo 'PROTOCOL_UI_SCAN_FAILED' | tee -a "$log"
  exit 1
fi
if git grep -nE 'cors[ _-]?relay|credential[ _-]?forward|open[ _-]?proxy|ssrf[ _-]?proxy|stream[ _-]?proxy' -- lib; then
  echo 'PROXY_BOUNDARY_SCAN_FAILED' | tee -a "$log"
  exit 1
fi
echo 'SECURITY_BOUNDARY_SCANS_PASS' | tee -a "$log"

rm -rf build/phase9-local-artifacts
amkdir=build/phase9-local-artifacts
mkdir -p "$amkdir"
cp build/app/outputs/flutter-apk/app-release.apk "$amkdir/samo-iptv-player-android-release.apk"
tar -czf "$amkdir/samo-iptv-player-web-release.tar.gz" -C build web
linux_bundle="$(find build/phase9-linux-stage -type d -path '*/build/linux/x64/release/bundle' -print -quit)"
test -n "$linux_bundle"
tar -czf "$amkdir/samo-iptv-player-linux-x64.tar.gz" -C "$(dirname "$linux_bundle")" bundle
export RELEASE_COMMIT="$(git rev-parse HEAD)"
export RELEASE_STATUS=DRY_RUN_VALIDATED
export RELEASE_REPOSITORY_ROOT="$PWD"
export RELEASE_ARTIFACT_ROOT="$PWD/$amkdir"
run scripts/validate_artifacts.sh "$amkdir/dist"
run python3 scripts/validate_release_manifest.py "$amkdir/dist/release-manifest.json" --version 0.1.5 --commit "$RELEASE_COMMIT" --require-artifacts
run jq -e '.artifacts | length == 3' "$amkdir/dist/release-manifest.json"

checked_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
cat > docs/evidence/phase9-local-quality.md <<'EOF'
# Phase 9 Local Quality Gate

**Checked at:** __CHECKED_AT__

| Check | Result |
|---|---|
| Dart format | PASS |
| Flutter analyzer | PASS |
| Flutter tests | PASS; see `build/phase9-local-gate.log` for exact count |
| Web release build/bootstrap | PASS |
| Linux release build | PASS |
| Android APK release build | PASS; build status only |
| Workflow YAML and release-stage validation | PASS |
| Repository automation validator | PASS |
| JSON and release-manifest schema validation | PASS |
| Badge/destination HTTP validation | PASS; see `build/phase9-badge-validation.json` |
| Artifact archive/SHA256 validation | PASS for real local APK/Web/Linux fixture packages; not a six-platform release claim |
| License evidence validator | PASS with explicit native libmpv/FFmpeg provenance boundary; see `build/phase9-license-validation.json` |
| License notice presence | PASS for repository and vendored Web notices; native media provenance remains external |
| Security boundary scans | PASS |
| Protected `docs/FINAL_AUDIT_REPORT.md` | UNCHANGED |

The local gate establishes implementation and packaging validation only. It does not establish Android runtime, physical audio, authorized IPTV playback, signing, store publication, notarization, or a public GitHub Release.
EOF
sed -i "s/__CHECKED_AT__/${checked_at}/" docs/evidence/phase9-local-quality.md

echo 'PHASE9_LOCAL_GATE_PASS' | tee -a "$log"
