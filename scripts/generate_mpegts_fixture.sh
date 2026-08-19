#!/usr/bin/env bash
set -Eeuo pipefail

OUT_DIR="${1:-.tmp/mpegts-fixture}"
DURATION_SECONDS="${MPEGTS_FIXTURE_DURATION_SECONDS:-6}"

case "$OUT_DIR" in
  /*) ;;
  *) OUT_DIR="$(pwd)/$OUT_DIR" ;;
esac

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

ffmpeg -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc=size=320x180:rate=30" \
  -f lavfi -i "sine=frequency=1000:sample_rate=48000" \
  -t "$DURATION_SECONDS" \
  -map 0:v:0 -map 1:a:0 \
  -c:v libx264 -preset veryfast -pix_fmt yuv420p \
  -g 60 -keyint_min 60 -sc_threshold 0 \
  -c:a aac -b:a 96k \
  -f mpegts \
  "$OUT_DIR/fixture.ts"

# ffprobe validates only the synthetic file’s container and codecs. It is not
# evidence that Samo IPTV Player opened, demuxed, decoded, or rendered a frame.
ffprobe -v error \
  -show_entries format=format_name,duration,size \
  -show_entries stream=index,codec_type,codec_name,width,height,sample_rate,duration \
  -of json "$OUT_DIR/fixture.ts" > "$OUT_DIR/ffprobe.json"

python3 - "$OUT_DIR" "$DURATION_SECONDS" <<'PY'
import json
import sys
from pathlib import Path

out = Path(sys.argv[1])
duration = float(sys.argv[2])
probe = json.loads((out / "ffprobe.json").read_text())
streams = probe.get("streams", [])
format_name = probe.get("format", {}).get("format_name", "")
assert (out / "fixture.ts").is_file()
assert "mpegts" in format_name.split(",")
assert any(s.get("codec_type") == "video" and s.get("codec_name") == "h264" for s in streams)
assert any(s.get("codec_type") == "audio" and s.get("codec_name") == "aac" for s in streams)
print(json.dumps({
    "fixture": str(out / "fixture.ts"),
    "duration_seconds": duration,
    "container": "mpegts",
    "bytes": (out / "fixture.ts").stat().st_size,
    "streams": streams,
}, indent=2))
PY
