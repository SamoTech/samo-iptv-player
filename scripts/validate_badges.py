from __future__ import annotations

import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlparse

import requests

ROOT = Path(__file__).resolve().parents[1]
README = ROOT / "README.md"
OUTPUT = ROOT / "build/phase9-badge-validation.json"
IMAGE_RE = re.compile(r"!\[[^\]]*\]\((https?://[^)]+)\)")
LINK_RE = re.compile(r"(?<!!)\[[^\]]+\]\((https?://[^)]+)\)")


def check(url: str, expect_image: bool) -> dict[str, object]:
    result: dict[str, object] = {"url": url, "expect_image": expect_image}
    try:
        response = requests.get(
            url,
            allow_redirects=True,
            stream=True,
            timeout=(10, 30),
            headers={"User-Agent": "SamoTech-IPTV-Player-badge-validator/1"},
        )
        content_type = response.headers.get("content-type", "")
        result.update(
            {
                "status": response.status_code,
                "final_url": response.url,
                "content_type": content_type,
                "http_ok": 200 <= response.status_code < 400,
                "content_type_ok": ("image/" in content_type.lower() or "svg" in content_type.lower()) if expect_image else True,
            }
        )
        response.close()
    except requests.RequestException as error:
        result.update({"status": None, "http_ok": False, "content_type_ok": False, "error": type(error).__name__})
    return result


def main() -> int:
    text = README.read_text(encoding="utf-8")
    image_urls = sorted(set(IMAGE_RE.findall(text)))
    destination_urls = sorted(set(LINK_RE.findall(text)))
    image_checks = [check(url, True) for url in image_urls]
    destination_checks = [check(url, False) for url in destination_urls]
    result = {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "image_badges": image_checks,
        "destinations": destination_checks,
        "badge_count": len(image_checks),
        "destination_count": len(destination_checks),
        "status": "PASS" if all(item["http_ok"] and item["content_type_ok"] for item in image_checks) and all(item["http_ok"] for item in destination_checks) else "FAIL",
    }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(json.dumps(result, indent=2, sort_keys=True))
    return 0 if result["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
