from __future__ import annotations

import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
milestone = "phase9_local_gate_passed_release_dry_run_hosted_final_checkpoint_pending"
for filename in ("MIGRATION_STATUS.json", "AI_TEAM_STATUS.json"):
    path = root / filename
    data = json.loads(path.read_text())
    data["status"] = "phase9_release_engineering_local_gate_passed_hosted_checkpoint_pending"
    data["last_verified_milestone" if filename == "MIGRATION_STATUS.json" else "current_milestone"] = milestone
    evidence = data.setdefault("evidence", {})
    evidence.update({
        "phase9_web_validation": "build/phase9-web-validation.json",
        "phase9_local_quality": "docs/evidence/phase9-local-quality.md",
        "phase9_badge_validation": "build/phase9-badge-validation.json",
        "phase9_license_validation": "build/phase9-license-validation.json",
        "phase9_local_artifact_manifest": "build/phase9-local-artifacts/dist/release-manifest.json",
    })
    if filename == "AI_TEAM_STATUS.json":
        data.setdefault("task_status", {})["P9-13"] = "DONE_vercel_http_bootstrap_headers_assets_spa_pass_current_url_verified"
        data.setdefault("task_status", {})["P9-14"] = "DONE_local_gate_135_tests_web_linux_android_workflow_json_artifact_badge_security_license_boundary_pass"
    path.write_text(json.dumps(data, indent=2) + "\n")

manifest_path = root / "docs/evidence/EVIDENCE_MANIFEST.json"
manifest = json.loads(manifest_path.read_text())
manifest["updated_milestone"] = milestone
entries = manifest.setdefault("entries", [])
items = [
    ("phase9-web-validation", "build/phase9-web-validation.json", "verified-current-vercel-http-bootstrap-headers-assets-spa-pass"),
    ("phase9-badge-validation", "build/phase9-badge-validation.json", "verified-badge-and-destination-http-content-type-pass"),
    ("phase9-license-validation", "build/phase9-license-validation.json", "verified-direct-and-web-license-coverage-native-provenance-external"),
    ("phase9-local-artifact-manifest", "build/phase9-local-artifacts/dist/release-manifest.json", "verified-three-real-local-fixture-packages-archive-sha256-manifest"),
]
by_id = {entry.get("id"): entry for entry in entries if isinstance(entry, dict)}
for ident, path, status in items:
    if ident in by_id:
        by_id[ident]["path"] = path
        by_id[ident]["status"] = status
    else:
        entries.append({"id": ident, "path": path, "status": status})
for entry in entries:
    if entry.get("id") == "phase9-local-quality":
        entry["status"] = "verified-format-analyze-135-tests-web-linux-android-workflow-json-artifact-badge-security-license-boundary"
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
print("PHASE9_LOCAL_EVIDENCE_REGISTERED")
