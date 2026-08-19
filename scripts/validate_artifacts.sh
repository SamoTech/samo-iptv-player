#!/usr/bin/env bash
set -euo pipefail

output_dir="${1:-dist}"
mkdir -p "$output_dir"

mapfile -t artifacts < <(find build . -type f \( -name '*.apk' -o -name '*.aab' -o -name '*.ipa' -o -name '*.zip' -o -name '*.tar.gz' -o -name '*.tar.xz' -o -name '*.dmg' -o -name '*.exe' \) -size +0c -print 2>/dev/null | sed 's#^\./##' | sort -u)
if [[ ${#artifacts[@]} -eq 0 ]]; then
  echo "No packaged artifacts were found in build/ or the downloaded artifact roots." >&2
  exit 1
fi

: > "$output_dir/SHA256SUMS"
for artifact in "${artifacts[@]}"; do
  sha256sum "$artifact" >> "$output_dir/SHA256SUMS"
done

version="$(sed -n 's/^version: *//p' pubspec.yaml | head -n 1)"
commit="$(git rev-parse HEAD)"
created_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
{
  printf '{\n'
  printf '  "version": "%s",\n' "$version"
  printf '  "commit": "%s",\n' "$commit"
  printf '  "createdAt": "%s",\n' "$created_at"
  printf '  "artifacts": [\n'
  for index in "${!artifacts[@]}"; do
    artifact="${artifacts[$index]}"
    comma=","; [[ $index -eq $((${#artifacts[@]} - 1)) ]] && comma=""
    size="$(stat -c '%s' "$artifact")"
    checksum="$(sha256sum "$artifact" | awk '{print $1}')"
    printf '    {"path": "%s", "bytes": %s, "sha256": "%s"}%s\n' "$artifact" "$size" "$checksum" "$comma"
  done
  printf '  ]\n'
  printf '}\n'
} > "$output_dir/release-manifest.json"

printf 'Validated %s artifact(s); wrote %s/SHA256SUMS and %s/release-manifest.json\n' "${#artifacts[@]}" "$output_dir" "$output_dir"
