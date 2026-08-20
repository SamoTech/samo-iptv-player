#!/usr/bin/env python3
"""Update release metadata after a validated GitHub Release publication."""

from __future__ import annotations

import argparse
import json
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest", type=Path, required=True)
    parser.add_argument("--release-url", required=True)
    parser.add_argument("--tag", required=True)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--release-date", required=True)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    release = json.loads(args.manifest.read_text(encoding="utf-8"))
    release["tag"] = args.tag
    release["commit"] = args.commit
    release["release_url"] = args.release_url
    release["release_status"] = "PUBLISHED"
    release["published_at"] = args.release_date
    for artifact in release.get("artifacts", []):
        filename = artifact["filename"]
        artifact["download_url"] = f"{args.release_url.rstrip('/')}/download/{filename}"
        artifact["release_status"] = "RELEASE_ARTIFACT_AVAILABLE"
    args.manifest.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")

    repo_manifest = Path("docs/evidence/RELEASE_MANIFEST.json")
    repo_manifest.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")

    readme_path = Path("README.md")
    readme = readme_path.read_text(encoding="utf-8")
    start = "<!-- RELEASE_METADATA_START -->"
    end = "<!-- RELEASE_METADATA_END -->"
    if start not in readme or end not in readme:
        raise SystemExit("README release metadata markers are missing")
    block = "\n".join(
        [
            start,
            f"- Latest release: [{args.tag}]({args.release_url})",
            f"- Release date: {args.release_date}",
            f"- Release commit: `{args.commit}`",
            end,
        ]
    )
    before, remainder = readme.split(start, 1)
    _, after = remainder.split(end, 1)
    readme_path.write_text(before + block + after, encoding="utf-8")
    print(f"Updated release metadata for {args.tag} at {args.release_url}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
