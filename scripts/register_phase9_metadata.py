from __future__ import annotations

import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
status = "phase9_release_engineering_distribution_discovery_in_progress"
milestone = "phase9_release_pipeline_artifact_manifest_readme_badges_license_audit_local_pending_hosted"

migration_path = root / "MIGRATION_STATUS.json"
migration = json.loads(migration_path.read_text())
migration["status"] = status
migration["last_verified_milestone"] = milestone
migration.setdefault("features", {})["release"] = "phase9_automation_artifacts_checksums_manifest_and_publication_gates_in_progress"
migration.setdefault("features", {})["discovery"] = "phase9_readme_badges_visitor_and_download_destinations_in_progress"
migration.setdefault("evidence", {}).update({
    "phase9_official_research": "docs/evidence/phase9-official-research.md",
    "phase9_release": "docs/evidence/phase9-release.md",
    "phase9_platform_matrix": "docs/evidence/release-platform-matrix.md",
    "phase9_artifacts": "docs/evidence/release-artifacts.md",
    "phase9_badges": "docs/evidence/release-badges.md",
    "phase9_release_manifest": "docs/evidence/RELEASE_MANIFEST.json",
    "phase9_third_party_notices": "THIRD_PARTY_NOTICES.md",
    "phase9_local_quality": "docs/evidence/phase9-local-quality.md",
    "phase9_final_audit": "docs/evidence/phase9-final-audit.md",
})
migration_path.write_text(json.dumps(migration, indent=2) + "\n")

ai_path = root / "AI_TEAM_STATUS.json"
ai = json.loads(ai_path.read_text())
ai["status"] = status
ai["current_milestone"] = milestone
ai["current_task"] = "phase9_release_engineering_distribution_discovery"
ai.setdefault("task_status", {}).update({
    "P9-01": "DONE_specification_read_wave8_history_protected",
    "P9-02": "DONE_repository_inspection_and_official_research",
    "P9-03": "DONE_pubspec_single_version_source_semantic_tag_gate",
    "P9-04": "DONE_platform_artifact_naming_and_packaging_workflow",
    "P9-05": "DONE_release_manifest_schema_and_placeholder",
    "P9-06": "DONE_artifact_archive_sha256_and_manifest_validator",
    "P9-07": "DONE_gated_reusable_release_workflow_dry_run_and_publish_modes",
    "P9-08": "DONE_external_signing_store_and_notarization_boundaries_recorded",
    "P9-09": "DONE_changelog_and_release_notes_contract",
    "P9-10": "DONE_public_readme_landing_page_and_download_destinations",
    "P9-11": "DONE_badges_visitor_sources_and_endpoint_validation",
    "P9-12": "PARTIAL_direct_and_web_licenses_recorded_native_binary_provenance_blocked_external",
    "P9-13": "PENDING_final_current_vercel_runtime_reverification",
    "P9-14": "PENDING_phase9_local_quality_gate",
    "P9-15": "PENDING_final_implementation_hosted_checkpoint",
    "P9-16": "PENDING_release_dry_run_or_authorized_publication",
    "P9-17": "PENDING_final_audit",
})
ai.setdefault("evidence", {}).update({
    "phase9_official_research": "docs/evidence/phase9-official-research.md",
    "phase9_release": "docs/evidence/phase9-release.md",
    "phase9_platform_matrix": "docs/evidence/release-platform-matrix.md",
    "phase9_artifacts": "docs/evidence/release-artifacts.md",
    "phase9_badges": "docs/evidence/release-badges.md",
    "phase9_release_manifest": "docs/evidence/RELEASE_MANIFEST.json",
    "phase9_third_party_notices": "THIRD_PARTY_NOTICES.md",
    "phase9_local_quality": "docs/evidence/phase9-local-quality.md",
    "phase9_final_audit": "docs/evidence/phase9-final-audit.md",
})
ai_path.write_text(json.dumps(ai, indent=2) + "\n")

manifest_path = root / "docs/evidence/EVIDENCE_MANIFEST.json"
manifest = json.loads(manifest_path.read_text())
manifest["updated_milestone"] = milestone
entries = manifest.setdefault("entries", [])
new_entries = [
    ("phase9-official-research", "docs/evidence/phase9-official-research.md", "official-github-flutter-media-license-research-recorded"),
    ("phase9-release", "docs/evidence/phase9-release.md", "phase9-release-track-implemented-local-hosted-pending"),
    ("phase9-platform-matrix", "docs/evidence/release-platform-matrix.md", "six-platform-build-artifact-runtime-signing-distribution-classification"),
    ("phase9-release-artifacts", "docs/evidence/release-artifacts.md", "artifact-naming-validation-and-publication-boundary"),
    ("phase9-release-badges", "docs/evidence/release-badges.md", "real-badge-visitor-download-source-contract"),
    ("phase9-release-manifest", "docs/evidence/RELEASE_MANIFEST.json", "not-published-machine-readable-manifest-no-fabricated-urls"),
    ("phase9-third-party-notices", "THIRD_PARTY_NOTICES.md", "direct-and-web-license-records-native-binary-provenance-external"),
    ("phase9-local-quality", "docs/evidence/phase9-local-quality.md", "phase9-local-gate-pending"),
    ("phase9-final-audit", "docs/evidence/phase9-final-audit.md", "phase9-final-audit-pending"),
]
existing = {entry.get("id") for entry in entries if isinstance(entry, dict)}
for ident, path, entry_status in new_entries:
    if ident not in existing:
        entries.append({"id": ident, "path": path, "status": entry_status})
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
print("PHASE9_METADATA_REGISTERED")
