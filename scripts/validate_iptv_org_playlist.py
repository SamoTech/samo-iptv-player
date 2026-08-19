#!/usr/bin/env python3
"""Bounded validation for a public iptv-org M3U playlist.

This intentionally fetches playlist metadata and probes only a small number of
stream headers. It never sends credentials and never downloads media bodies.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from urllib.parse import urlparse

import requests


EXTINF_RE = re.compile(r"^#EXTINF:[^,]*,(.*)$")


def parse_playlist(text: str) -> list[dict[str, str]]:
    entries: list[dict[str, str]] = []
    pending_title: str | None = None
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        match = EXTINF_RE.match(line)
        if match:
            pending_title = match.group(1).strip()
            continue
        if pending_title is not None and line.startswith(("http://", "https://")):
            entries.append({"title": pending_title, "url": line})
            pending_title = None
    return entries


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "url",
        nargs="?",
        default="https://iptv-org.github.io/iptv/categories/public.m3u",
    )
    parser.add_argument("--max-probes", type=int, default=5)
    args = parser.parse_args()

    session = requests.Session()
    session.headers.update({"User-Agent": "SamoTech-IPTV-Player-public-playlist-check/1"})
    playlist_response = session.get(args.url, timeout=(10, 30), stream=True)
    playlist_response.raise_for_status()
    body = playlist_response.raw.read(512 * 1024 + 1)
    if len(body) > 512 * 1024:
        raise RuntimeError("playlist exceeded the bounded 512 KiB validation limit")
    text = body.decode("utf-8-sig", errors="replace")
    entries = parse_playlist(text)

    probes: list[dict[str, object]] = []
    for entry in entries[: max(0, args.max_probes)]:
        parsed = urlparse(entry["url"])
        result: dict[str, object] = {
            "title": entry["title"],
            "host": parsed.hostname,
            "scheme": parsed.scheme,
            "url": entry["url"],
        }
        try:
            response = session.head(
                entry["url"],
                allow_redirects=True,
                timeout=(5, 8),
                stream=True,
            )
            result.update(
                {
                    "status": response.status_code,
                    "final_url_host": urlparse(response.url).hostname,
                    "content_type": response.headers.get("content-type"),
                    "accept_ranges": response.headers.get("accept-ranges"),
                }
            )
            response.close()
        except requests.RequestException as error:
            result["error"] = type(error).__name__
        probes.append(result)

    output = {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "playlist_url": args.url,
        "playlist_http_status": playlist_response.status_code,
        "playlist_content_type": playlist_response.headers.get("content-type"),
        "playlist_bytes_checked": len(body),
        "entry_count": len(entries),
        "probes": probes,
    }
    print(json.dumps(output, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
