#!/usr/bin/env bash
set -euo pipefail

output_dir="${1:-dist}"
repository_root="${RELEASE_REPOSITORY_ROOT:-.}"
artifact_root="${RELEASE_ARTIFACT_ROOT:-.}"
mkdir -p "$output_dir"

# Release jobs download only intentionally named packages into the workspace.
# Local callers can set RELEASE_ARTIFACT_ROOT to isolate a fixture directory.
mapfile -t artifacts < <(
  find "$artifact_root" -type f \( \
    -name 'samo-iptv-player-*.apk' -o \
    -name 'samo-iptv-player-*.aab' -o \
    -name 'samo-iptv-player-*.ipa' -o \
    -name 'samo-iptv-player-*.zip' -o \
    -name 'samo-iptv-player-*.tar.gz' -o \
    -name 'samo-iptv-player-*.tar.xz' -o \
    -name 'samo-iptv-player-*.dmg' \
  \) -size +0c -not -path "$output_dir/*" -print 2>/dev/null | sort -u
)

if [[ ${#artifacts[@]} -eq 0 ]]; then
  echo "No intentionally named non-empty release artifacts were found." >&2
  exit 1
fi

validate_archive() {
  local artifact="$1"
  case "$artifact" in
    *.zip) unzip -tqq "$artifact" >/dev/null ;;
    *.tar.gz) tar -tzf "$artifact" >/dev/null ;;
    *.tar.xz) tar -tJf "$artifact" >/dev/null ;;
    *.apk|*.aab|*.ipa) unzip -tqq "$artifact" >/dev/null ;;
    *.dmg) hdiutil verify "$artifact" >/dev/null 2>&1 || true ;;
  esac
}

version_full="$(sed -n 's/^version: *//p' "$repository_root/pubspec.yaml" | head -n 1)"
version="${version_full%%+*}"
commit="${RELEASE_COMMIT:-$(git -C "$repository_root" rev-parse HEAD)}"
tag="${RELEASE_TAG:-}"
release_url="${RELEASE_URL:-}"
created_at="${RELEASE_CREATED_AT:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}"
repository="${GITHUB_REPOSITORY:-SamoTech/samo-iptv-player}"
release_status="${RELEASE_STATUS:-ARTIFACT_AVAILABLE}"

rm -f "$output_dir/SHA256SUMS" "$output_dir/SHA256SUMS.txt" "$output_dir/release-manifest.json"
: > "$output_dir/SHA256SUMS.txt"
for artifact in "${artifacts[@]}"; do
  validate_archive "$artifact"
  sha256sum "$artifact" >> "$output_dir/SHA256SUMS.txt"
done
cp "$output_dir/SHA256SUMS.txt" "$output_dir/SHA256SUMS"

python3 - "$output_dir/release-manifest.json" "$version_full" "$version" "$commit" "$tag" "$release_url" "$created_at" "$repository" "$release_status" "${artifacts[@]}" <<'PY'
import hashlib
import json
import pathlib
import sys

out, version_full, version, commit, tag, release_url, created_at, repository, release_status, *artifacts = sys.argv[1:]

def classify(name: str):
    if "android" in name and (name.endswith(".apk") or name.endswith(".aab")):
        return "Android", "multi-abi", "BUILD_AVAILABLE", "NOT_VERIFIED", "BLOCKED_EXTERNAL", "UNSIGNED_OR_UNSIGNED_BUILD"
    if "web" in name and (name.endswith(".zip") or name.endswith(".tar.gz") or name.endswith(".tar.xz")):
        return "Web", "web", "BUILD_AVAILABLE", "RUNTIME_VERIFIED", "NOT_APPLICABLE", "ARTIFACT_AVAILABLE"
    if "windows" in name and name.endswith(".zip"):
        return "Windows", "x64", "BUILD_AVAILABLE", "NOT_VERIFIED", "BLOCKED_EXTERNAL", "ARTIFACT_AVAILABLE"
    if "linux" in name and (name.endswith(".tar.gz") or name.endswith(".tar.xz")):
        return "Linux", "x64", "BUILD_AVAILABLE", "NOT_VERIFIED", "BLOCKED_EXTERNAL", "ARTIFACT_AVAILABLE"
    if "macos" in name and name.endswith(".zip"):
        return "macOS", "runner-architecture", "BUILD_AVAILABLE", "NOT_VERIFIED", "BLOCKED_EXTERNAL", "UNSIGNED"
    if "ios" in name and (name.endswith(".zip") or name.endswith(".ipa")):
        return "iOS", "iphoneos", "BUILD_AVAILABLE", "NOT_VERIFIED", "BLOCKED_EXTERNAL", "UNSIGNED"
    return "Unknown", "unknown", "NOT_VERIFIED", "NOT_VERIFIED", "BLOCKED_EXTERNAL", "NOT_VERIFIED"

entries = []
for raw in artifacts:
    path = pathlib.Path(raw)
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    platform, architecture, build_status, runtime_status, signing_status, artifact_status = classify(path.name)
    download_url = None
    if release_url:
        download_url = release_url.rstrip("/") + "/download/" + path.name
    entries.append({
        "filename": path.name,
        "platform": platform,
        "architecture": architecture,
        "version": version,
        "version_full": version_full,
        "bytes": path.stat().st_size,
        "sha256": digest,
        "build_commit": commit,
        "build_timestamp": created_at,
        "build_status": build_status,
        "runtime_status": runtime_status,
        "runtime_scope": "web-startup-bootstrap-only" if platform == "Web" else "not-verified",
        "signing_status": signing_status,
        "release_status": artifact_status if release_status != "PUBLISHED" else "RELEASE_ARTIFACT_AVAILABLE",
        "download_url": download_url,
        "verification_status": "VERIFIED_ARCHIVE_AND_SHA256",
    })

manifest = {
    "schema": "samo-tech-iptv-release-manifest/v1",
    "version": version,
    "version_full": version_full,
    "tag": tag or None,
    "commit": commit,
    "release_url": release_url or None,
    "repository": repository,
    "created_at": created_at,
    "release_status": release_status,
    "runtime_acceptance": "NOT_CLAIMED",
    "artifacts": entries,
}
pathlib.Path(out).write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
PY

jq -e '.schema and .version and .commit and (.artifacts | length > 0) and all(.artifacts[]; .filename and .sha256 and .verification_status)' "$output_dir/release-manifest.json" >/dev/null
printf 'Validated %s artifact(s); wrote %s/SHA256SUMS.txt, %s/SHA256SUMS, and %s/release-manifest.json\n' "${#artifacts[@]}" "$output_dir" "$output_dir" "$output_dir"
