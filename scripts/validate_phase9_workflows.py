from __future__ import annotations

import json
from pathlib import Path

import yaml

root = Path(__file__).resolve().parents[1]
workflow_dir = root / ".github/workflows"
required_files = [
    "flutter-ci.yml",
    "security.yml",
    "flutter-build.yml",
    "flutter-release.yml",
    "vercel-deploy.yml",
]
required_release_terms = [
    "prepare",
    "ci",
    "security",
    "build",
    "publish",
    "SHA256SUMS.txt",
    "release-manifest.json",
    "generate_release_notes",
]
for filename in required_files:
    path = workflow_dir / filename
    text = path.read_text(encoding="utf-8")
    assert "\t" not in text, f"tabs in {path}"
    parsed = yaml.safe_load(text)
    assert parsed and parsed.get("name") and parsed.get("jobs"), f"missing name/jobs: {path}"
    print(f"VALID_YAML {path}")

for filename in ("flutter-ci.yml", "security.yml", "flutter-build.yml"):
    text = (workflow_dir / filename).read_text(encoding="utf-8")
    assert "workflow_call:" in text, f"missing reusable call in {filename}"

release_text = (workflow_dir / "flutter-release.yml").read_text(encoding="utf-8")
for term in required_release_terms:
    assert term in release_text, f"missing release term: {term}"
for forbidden in ("keystore", "storePassword", "keyPassword", "PRIVATE_KEY", ".env"):
    assert forbidden not in release_text, f"forbidden secret material in release workflow: {forbidden}"

print(json.dumps({"status": "PASS", "workflows": required_files}, indent=2))
