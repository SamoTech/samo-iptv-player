#!/usr/bin/env python3
"""Bounded validation for multiple public iptv-org M3U lists.

The validator fetches only playlist metadata and probes a small number of stream
headers per list. It sends no credentials and never downloads media bodies.
The URLs are opt-in external test references, not bundled application content.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlparse

import requests

from validate_iptv_org_playlist import parse_playlist


DEFAULT_LISTS = {
    "category_public": "https://iptv-org.github.io/iptv/categories/public.m3u",
    "category_news": "https://iptv-org.github.io/iptv/categories/news.m3u",
    "category_weather": "https://iptv-org.github.io/iptv/categories/weather.m3u",
    "country_gb": "https://iptv-org.github.io/iptv/countries/uk.m3u",
    "country_us": "https://iptv-org.github.io/iptv/countries/us.m3u",
    "country_de": "https://iptv-org.github.io/iptv/countries/de.m3u",
    "language_english": "https://iptv-org.github.io/iptv/languages/eng.m3u",
    "language_french": "https://iptv-org.github.io/iptv/languages/fra.m3u",
    "language_spanish": "https://iptv-org.github.io/iptv/languages/spa.m3u",
}


def bounded_fetch(
    session: requests.Session, url: str, max_bytes: int
) -> tuple[dict[str, object], list[dict[str, str]]]:
    metadata: dict[str, object] = {
        "url": url,
        "host": urlparse(url).hostname,
    }
    try:
        response = session.get(url, timeout=(10, 30), stream=True)
        metadata.update(
            {
                "http_status": response.status_code,
                "content_type": response.headers.get("content-type"),
                "final_url": response.url,
                "final_host": urlparse(response.url).hostname,
            }
        )
        response.raise_for_status()
        body = response.raw.read(max_bytes + 1)
        response.close()
        if len(body) > max_bytes:
            metadata["error"] = f"playlist_exceeded_{max_bytes}_bytes"
            return metadata, []
        text = body.decode("utf-8-sig", errors="replace")
        entries = parse_playlist(text)
        metadata["playlist_bytes_checked"] = len(body)
        metadata["entry_count"] = len(entries)
        return metadata, entries
    except requests.RequestException as error:
        metadata["error"] = type(error).__name__
        return metadata, []
    except UnicodeError as error:
        metadata["error"] = type(error).__name__
        return metadata, []


def probe_entries(
    session: requests.Session, entries: list[dict[str, str]], max_probes: int
) -> list[dict[str, object]]:
    probes: list[dict[str, object]] = []
    for entry in entries[: max(0, max_probes)]:
        stream_url = entry["url"]
        parsed = urlparse(stream_url)
        result: dict[str, object] = {
            "title": entry["title"],
            "host": parsed.hostname,
            "scheme": parsed.scheme,
            "url": stream_url,
        }
        try:
            response = session.head(
                stream_url,
                allow_redirects=True,
                timeout=(5, 8),
                stream=True,
            )
            result.update(
                {
                    "status": response.status_code,
                    "final_url_host": urlparse(response.url).hostname,
                    "content_type": response.headers.get("content-type"),
                    "access_control_allow_origin": response.headers.get(
                        "access-control-allow-origin"
                    ),
                    "location": bool(response.history),
                }
            )
            response.close()
        except requests.RequestException as error:
            result["error"] = type(error).__name__
        probes.append(result)
    return probes


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--max-probes-per-list", type=int, default=2)
    parser.add_argument("--max-bytes", type=int, default=512 * 1024)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()

    session = requests.Session()
    session.headers.update(
        {"User-Agent": "SamoTech-IPTV-Player-public-playlist-matrix-check/1"}
    )
    results: list[dict[str, object]] = []
    for list_id, url in DEFAULT_LISTS.items():
        metadata, entries = bounded_fetch(session, url, args.max_bytes)
        result: dict[str, object] = {
            "list_id": list_id,
            "playlist_url": url,
            **metadata,
            "probes": probe_entries(session, entries, args.max_probes_per_list),
        }
        results.append(result)

    output = {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "policy": {
            "external_opt_in_only": True,
            "credentials_used": False,
            "media_bodies_downloaded": False,
            "max_probes_per_list": args.max_probes_per_list,
            "max_playlist_bytes": args.max_bytes,
        },
        "lists": results,
        "summary": {
            "list_count": len(results),
            "http_success_lists": sum(
                1
                for result in results
                if isinstance(result.get("http_status"), int)
                and 200 <= result["http_status"] < 300
            ),
            "lists_with_entries": sum(
                1 for result in results if int(result.get("entry_count", 0) or 0) > 0
            ),
        },
    }
    rendered = json.dumps(output, indent=2, sort_keys=True) + "\n"
    if args.output:
        args.output.write_text(rendered, encoding="utf-8")
    else:
        sys.stdout.write(rendered)
    return 0


if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).parent))
    raise SystemExit(main())
