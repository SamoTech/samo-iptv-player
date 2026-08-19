#!/usr/bin/env bash
set -Eeuo pipefail

OUT_DIR="${1:-.tmp/hls-fixture}"
DURATION_SECONDS="${HLS_FIXTURE_DURATION_SECONDS:-6}"
SEGMENT_SECONDS="${HLS_FIXTURE_SEGMENT_SECONDS:-2}"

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
  -f hls \
  -hls_time "$SEGMENT_SECONDS" \
  -hls_playlist_type vod \
  -hls_segment_filename "$OUT_DIR/segment-%02d.ts" \
  "$OUT_DIR/fixture.m3u8"

# ffprobe is used only to validate the synthetic fixture’s local media streams;
# it is not evidence that Samo IPTV Player decoded an HLS frame.
ffprobe -v error -show_entries stream=index,codec_type,codec_name,width,height,sample_rate,duration \
  -of json "$OUT_DIR/fixture.m3u8" > "$OUT_DIR/ffprobe.json"

python3 - "$OUT_DIR" "$DURATION_SECONDS" "$SEGMENT_SECONDS" <<'PY'
import json
import sys
from pathlib import Path

out = Path(sys.argv[1])
duration = float(sys.argv[2])
segment_seconds = float(sys.argv[3])
playlist = out / "fixture.m3u8"
probe = json.loads((out / "ffprobe.json").read_text())
text = playlist.read_text()
streams = probe.get("streams", [])
assert text.startswith("#EXTM3U\n")
assert "#EXT-X-TARGETDURATION:" in text
assert "#EXT-X-ENDLIST" in text
assert any(s.get("codec_type") == "video" and s.get("codec_name") == "h264" for s in streams)
assert any(s.get("codec_type") == "audio" and s.get("codec_name") == "aac" for s in streams)
segments = sorted(out.glob("segment-*.ts"))
assert segments, "no HLS segments generated"
print(json.dumps({
    "fixture": str(playlist),
    "duration_seconds": duration,
    "segment_seconds": segment_seconds,
    "segment_count": len(segments),
    "playlist_bytes": playlist.stat().st_size,
    "segments": [p.name for p in segments],
    "streams": streams,
}, indent=2))
PY
