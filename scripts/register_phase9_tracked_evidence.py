from __future__ import annotations

import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
for filename in ("MIGRATION_STATUS.json", "AI_TEAM_STATUS.json"):
    path = root / filename
    data = json.loads(path.read_text())
    data.setdefault("evidence", {}).update({
        "phase9_web_validation": "docs/evidence/phase9-web-validation.json",
        "phase9_badge_validation": "docs/evidence/phase9-badge-validation.json",
        "phase9_license_validation": "docs/evidence/phase9-license-validation.json",
        "phase9_local_artifact_manifest": "docs/evidence/phase9-local-artifact-manifest.json",
        "phase9_local_checksums": "docs/evidence/phase9-local-SHA256SUMS.txt",
    })
    path.write_text(json.dumps(data, indent=2) + "\n")

manifest_path = root / "docs/evidence/EVIDENCE_MANIFEST.json"
manifest = json.loads(manifest_path.read_text())
by_id = {entry.get("id"): entry for entry in manifest.get("entries", []) if isinstance(entry, dict)}
updates = {
    "phase9-web-validation": ("docs/evidence/phase9-web-validation.json", "verified-current-vercel-http-bootstrap-headers-assets-spa-pass"),
    "phase9-badge-validation": ("docs/evidence/phase9-badge-validation.json", "verified-badge-and-destination-http-content-type-pass"),
    "phase9-license-validation": ("docs/evidence/phase9-license-validation.json", "verified-direct-and-web-license-coverage-native-provenance-external"),
    "phase9-local-artifact-manifest": ("docs/evidence/phase9-local-artifact-manifest.json", "verified-three-real-local-fixture-packages-archive-sha256-manifest"),
    "phase9-local-checksums": ("docs/evidence/phase9-local-SHA256SUMS.txt", "verified-three-local-fixture-package-sha256-values"),
}
for ident, (path, status) in updates.items():
    if ident in by_id:
        by_id[ident]["path"] = path
        by_id[ident]["status"] = status
    else:
        manifest.setdefault("entries", []).append({"id": ident, "path": path, "status": status})
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
print("PHASE9_TRACKED_EVIDENCE_REGISTERED")
