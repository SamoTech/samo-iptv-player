from __future__ import annotations

import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
milestone = "phase9_local_gate_passed_release_dry_run_hosted_final_checkpoint_pending"
for filename in ("MIGRATION_STATUS.json", "AI_TEAM_STATUS.json"):
    path = root / filename
    data = json.loads(path.read_text())
    data["last_verified_milestone" if filename == "MIGRATION_STATUS.json" else "current_milestone"] = milestone
    data["status"] = "phase9_release_engineering_local_gate_passed_hosted_checkpoint_pending"
    if filename == "AI_TEAM_STATUS.json":
        data.setdefault("task_status", {})["P9-13"] = "DONE_vercel_http_bootstrap_headers_assets_spa_pass_current_url_verified"
        data.setdefault("task_status", {})["P9-14"] = "DONE_local_gate_135_tests_web_linux_android_workflow_json_artifact_badge_security_license_boundary_pass"
    data.setdefault("evidence", {})["phase9_web_validation"] = "build/phase9-web-validation.json"
    data.setdefault("evidence", {})["phase9_local_quality"] = "docs/evidence/phase9-local-quality.md"
    path.write_text(json.dumps(data, indent=2) + "\n")

manifest_path = root / "docs/evidence/EVIDENCE_MANIFEST.json"
manifest = json.loads(manifest_path.read_text())
manifest["updated_milestone"] = milestone
for entry in manifest.get("entries", []):
    if entry.get("id") == "phase9-local-quality":
        entry["status"] = "verified-format-analyze-135-tests-web-linux-android-workflow-json-artifact-badge-security-license-boundary"
    if entry.get("id") == "phase9-release":
        entry["status"] = "implemented-local-gate-pass-hosted-final-checkpoint-pending"
manifest.setdefault("entries", []).append({"id": "phase9-web-validation", "path": "build/phase9-web-validation.json", "status": "verified-current-vercel-http-bootstrap-headers-assets-spa-pass"}) if not any(e.get("id") == "phase9-web-validation" for e in manifest.get("entries", [])) else None
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
print("PHASE9_PROGRESS_UPDATED")
