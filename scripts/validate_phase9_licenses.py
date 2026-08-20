from __future__ import annotations

import json
from datetime import datetime, timezone
from pathlib import Path

root = Path(__file__).resolve().parents[1]
pubspec = (root / "pubspec.yaml").read_text(encoding="utf-8")
notices = (root / "THIRD_PARTY_NOTICES.md").read_text(encoding="utf-8")
hls_notice_path = root / "build/web/vendor/hlsjs-LICENSE"
hls_notice = hls_notice_path.read_text(encoding="utf-8") if hls_notice_path.exists() else ""
required_packages = [
    "cupertino_icons",
    "flutter_riverpod",
    "xml",
    "drift",
    "drift_flutter",
    "flutter_secure_storage",
    "media_kit",
    "media_kit_video",
    "media_kit_libs_video",
    "http",
    "web",
]
missing = [package for package in required_packages if package not in pubspec or package not in notices]
assert not missing, missing
assert hls_notice_path.exists()
assert "Apache" in hls_notice or "apache" in hls_notice.lower()
assert "FFmpeg" in notices and "libmpv" in notices
assert "BLOCKED_EXTERNAL" in notices
result = {
    "checked_at": datetime.now(timezone.utc).isoformat(),
    "direct_packages_checked": required_packages,
    "hls_notice": str(hls_notice_path.relative_to(root)),
    "native_media_status": "BLOCKED_EXTERNAL_EXACT_BINARY_PROVENANCE_AND_SOURCE_OFFER_PENDING",
    "status": "PASS_WITH_EXPLICIT_NATIVE_BOUNDARY",
}
output = root / "build/phase9-license-validation.json"
output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
print(json.dumps(result, indent=2))
