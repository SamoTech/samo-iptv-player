from __future__ import annotations

import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path

root = Path(__file__).resolve().parents[1]
version_full = next(line.split(":", 1)[1].strip() for line in (root / "pubspec.yaml").read_text().splitlines() if line.startswith("version:"))
version = version_full.split("+", 1)[0]
commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
manifest = {
    "schema": "samo-tech-iptv-release-manifest/v1",
    "version": version,
    "version_full": version_full,
    "tag": None,
    "commit": commit,
    "release_url": None,
    "repository": "SamoTech/samo-iptv-player",
    "created_at": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
    "release_status": "NOT_PUBLISHED",
    "runtime_acceptance": "NOT_CLAIMED",
    "platforms": [
        {"platform": "Android", "build_status": "BUILD_AVAILABLE", "artifact_status": "RELEASE_ARTIFACT_AVAILABLE_IN_CI", "runtime_status": "NOT_VERIFIED", "signing_status": "BLOCKED_EXTERNAL", "distribution_status": "GITHUB_RELEASE_PREPARED_PLAY_CREDENTIALS_BLOCKED"},
        {"platform": "Web", "build_status": "BUILD_AVAILABLE", "artifact_status": "RELEASE_ARTIFACT_AVAILABLE_IN_CI", "runtime_status": "VERIFIED_WEB_BOOTSTRAP_ONLY", "signing_status": "NOT_APPLICABLE", "distribution_status": "VERCEL_AVAILABLE"},
        {"platform": "Windows", "build_status": "BUILD_AVAILABLE", "artifact_status": "RELEASE_ARTIFACT_AVAILABLE_IN_CI", "runtime_status": "NOT_VERIFIED", "signing_status": "BLOCKED_EXTERNAL", "distribution_status": "GITHUB_RELEASE_PREPARED"},
        {"platform": "Linux", "build_status": "BUILD_AVAILABLE", "artifact_status": "RELEASE_ARTIFACT_AVAILABLE_IN_CI", "runtime_status": "NOT_VERIFIED_FOR_RELEASE_ARTIFACT", "signing_status": "BLOCKED_EXTERNAL", "distribution_status": "GITHUB_RELEASE_PREPARED"},
        {"platform": "macOS", "build_status": "BUILD_AVAILABLE", "artifact_status": "RELEASE_ARTIFACT_AVAILABLE_IN_CI", "runtime_status": "NOT_VERIFIED", "signing_status": "BLOCKED_EXTERNAL_UNSIGNED_NOTARIZATION", "distribution_status": "GITHUB_RELEASE_PREPARED"},
        {"platform": "iOS", "build_status": "BUILD_AVAILABLE", "artifact_status": "UNSIGNED_VALIDATION_IN_CI", "runtime_status": "NOT_VERIFIED", "signing_status": "BLOCKED_EXTERNAL_APPLE_CREDENTIALS", "distribution_status": "NO_APP_STORE_CLAIM"},
    ],
    "artifacts": [],
}
(root / "docs/evidence/RELEASE_MANIFEST.json").write_text(json.dumps(manifest, indent=2) + "\n")
print(json.dumps(manifest, indent=2))
