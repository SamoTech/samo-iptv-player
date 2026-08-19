#!/usr/bin/env python3
"""Validate a deployed Flutter Web development preview.

The checker performs bounded HTTP requests against an actual deployment. It
never sends provider credentials and records only response metadata, required
asset availability, route fallback, deployment identity, and explicit runtime
limitations. HTTP/static success is not browser, device, persistence, or HLS
playback success.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urljoin

import requests


REQUIRED_ASSETS = (
    "",
    "flutter_bootstrap.js",
    "main.dart.js",
    "sqlite3.wasm",
    "drift_worker.js",
)

SPA_ROUTES = (
    "settings",
    "live-tv",
    "movies",
    "series",
    "epg",
    "favorites",
    "history",
    "provider-management",
    "smart-import",
    "player",
)


def check_url(
    session: requests.Session,
    base_url: str,
    path: str,
    *,
    expect_html: bool = False,
) -> dict[str, object]:
    normalized_path = "/" if not path else f"/{path.lstrip('/')}"
    url = urljoin(base_url.rstrip("/") + "/", path)
    result: dict[str, object] = {
        "path": normalized_path,
        "url": url,
        "expected_html": expect_html,
    }
    try:
        response = session.get(url, allow_redirects=True, stream=True, timeout=(10, 30))
        content_type = response.headers.get("content-type")
        result.update(
            {
                "status": response.status_code,
                "final_url": response.url,
                "content_type": content_type,
                "content_length": response.headers.get("content-length"),
                "coop": response.headers.get("cross-origin-opener-policy"),
                "coep": response.headers.get("cross-origin-embedder-policy"),
                "nosniff": response.headers.get("x-content-type-options"),
                "referrer_policy": response.headers.get("referrer-policy"),
                "frame_protection": response.headers.get("x-frame-options"),
            }
        )
        response.raw.read(1024)
        response.close()
        if expect_html:
            result["html_ok"] = response.status_code == 200 and isinstance(content_type, str) and "text/html" in content_type.lower()
    except requests.RequestException as error:
        result["error"] = type(error).__name__
        if expect_html:
            result["html_ok"] = False
    return result


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("url")
    parser.add_argument("--commit", required=True)
    parser.add_argument("--workflow-run", required=True)
    parser.add_argument("--build-version", required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    base_url = args.url if args.url.endswith("/") else args.url + "/"
    session = requests.Session()
    session.headers.update({"User-Agent": "SamoTech-IPTV-Player-web-health-check/2"})
    asset_checks = [
        check_url(session, base_url, path, expect_html=path == "")
        for path in REQUIRED_ASSETS
    ]
    route_checks = [check_url(session, base_url, path, expect_html=True) for path in SPA_ROUTES]
    checks = asset_checks + route_checks

    asset_http_ok = all(check.get("status") == 200 for check in asset_checks)
    root = asset_checks[0]
    required_header_names = (
        "coop",
        "coep",
        "nosniff",
        "referrer_policy",
        "frame_protection",
    )
    headers_ok = all(
        all(check.get(name) == expected for name, expected in {
            "coop": "same-origin",
            "coep": "require-corp",
            "nosniff": "nosniff",
            "referrer_policy": "no-referrer",
            "frame_protection": "DENY",
        }.items())
        for check in asset_checks
    )
    wasm_mime_ok = any(
        check.get("path") == "/sqlite3.wasm"
        and isinstance(check.get("content_type"), str)
        and "application/wasm" in check["content_type"].lower()
        for check in asset_checks
    )
    spa_fallback_ok = all(
        check.get("status") == 200 and check.get("html_ok") is True
        for check in route_checks
    )
    http_and_assets_ok = asset_http_ok and wasm_mime_ok
    required_headers_ok = headers_ok and wasm_mime_ok
    result = {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "url": base_url,
        "deployment_url": base_url,
        "commit": args.commit,
        "workflow_run": args.workflow_run,
        "build_version": args.build_version,
        "checks": checks,
        "asset_checks": asset_checks,
        "spa_route_checks": route_checks,
        "http_and_assets_ok": http_and_assets_ok,
        "required_headers_ok": required_headers_ok,
        "spa_fallback_ok": spa_fallback_ok,
        "browser_runtime": "NOT_TESTED_BY_HTTP_CHECK",
        "limitations": [
            "HTTP 200 and SPA fallback do not prove browser bootstrap success.",
            "Static assets do not prove Drift persistence after reload.",
            "No physical-device, native-runtime, or decoded-frame HLS evidence is produced by this checker.",
        ],
        "status": "PASS" if http_and_assets_ok and required_headers_ok and spa_fallback_ok else "FAIL",
    }
    args.output.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(json.dumps(result, indent=2, sort_keys=True))
    return 0 if result["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
