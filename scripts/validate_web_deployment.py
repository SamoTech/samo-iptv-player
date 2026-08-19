#!/usr/bin/env python3
"""Validate a deployed Flutter Web development preview.

The checker performs bounded HTTP requests against a public deployment. It
never sends provider credentials and records only response metadata, required
asset availability, and deployment identity supplied by the workflow.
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


def check_url(session: requests.Session, base_url: str, path: str) -> dict[str, object]:
    url = urljoin(base_url.rstrip("/") + "/", path)
    result: dict[str, object] = {"path": "/" + path, "url": url}
    try:
        response = session.get(url, allow_redirects=True, stream=True, timeout=(10, 30))
        result.update(
            {
                "status": response.status_code,
                "final_url": response.url,
                "content_type": response.headers.get("content-type"),
                "content_length": response.headers.get("content-length"),
                "coop": response.headers.get("cross-origin-opener-policy"),
                "coep": response.headers.get("cross-origin-embedder-policy"),
                "nosniff": response.headers.get("x-content-type-options"),
            }
        )
        response.raw.read(1024)
        response.close()
    except requests.RequestException as error:
        result["error"] = type(error).__name__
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
    session.headers.update({"User-Agent": "SamoTech-IPTV-Player-web-health-check/1"})
    checks = [check_url(session, base_url, path) for path in REQUIRED_ASSETS]

    successful = all(check.get("status") == 200 for check in checks)
    root = checks[0]
    headers_ok = (
        root.get("coop") == "same-origin"
        and root.get("coep") == "require-corp"
        and root.get("nosniff") == "nosniff"
        and any(
            check.get("path") == "/sqlite3.wasm"
            and isinstance(check.get("content_type"), str)
            and "application/wasm" in check["content_type"]
            for check in checks
        )
    )
    result = {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "deployment_url": base_url,
        "commit": args.commit,
        "workflow_run": args.workflow_run,
        "build_version": args.build_version,
        "checks": checks,
        "http_and_assets_ok": successful,
        "required_headers_ok": headers_ok,
        "status": "PASS" if successful and headers_ok else "FAIL",
    }
    args.output.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(json.dumps(result, indent=2, sort_keys=True))
    return 0 if successful and headers_ok else 1


if __name__ == "__main__":
    sys.exit(main())
