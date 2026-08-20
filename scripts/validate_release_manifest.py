from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("manifest", type=Path)
    parser.add_argument("--version", required=True)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--tag")
    parser.add_argument("--require-artifacts", action="store_true")
    args = parser.parse_args()
    data = json.loads(args.manifest.read_text(encoding="utf-8"))
    assert data["schema"] == "samo-tech-iptv-release-manifest/v1"
    assert data["version"] == args.version
    assert re.fullmatch(r"[0-9a-f]{40}", data["commit"])
    assert data["commit"] == args.commit
    if args.tag:
        assert data["tag"] == args.tag
        assert data["release_url"] and data["release_url"].startswith("https://github.com/")
    else:
        assert data["tag"] is None
        assert data["release_url"] is None
    artifacts = data.get("artifacts", [])
    if args.require_artifacts:
        assert artifacts
    for artifact in artifacts:
        for field in ("filename", "platform", "architecture", "version", "bytes", "sha256", "build_commit", "build_timestamp", "build_status", "runtime_status", "signing_status", "release_status", "verification_status"):
            assert field in artifact, field
        assert artifact["version"] == args.version
        assert artifact["bytes"] > 0
        assert re.fullmatch(r"[0-9a-f]{64}", artifact["sha256"])
        assert artifact["verification_status"] == "VERIFIED_ARCHIVE_AND_SHA256"
        if args.tag:
            assert artifact["download_url"] and artifact["download_url"].startswith(data["release_url"] + "/download/")
        else:
            assert artifact["download_url"] is None
    print(f"VALID_RELEASE_MANIFEST {args.manifest} artifacts={len(artifacts)}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (AssertionError, KeyError, json.JSONDecodeError) as error:
        print(f"INVALID_RELEASE_MANIFEST: {error}", file=sys.stderr)
        raise SystemExit(1)
