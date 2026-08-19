# Protocol Fixture Evidence

## MPEG-TS fixture

`scripts/generate_mpegts_fixture.sh` generated a six-second local MPEG-TS fixture using synthetic FFmpeg `testsrc` video and `sine` audio. `ffprobe` validated an MPEG-TS container with H.264 video at 320×180 and AAC audio at 48 kHz. The fixture was served only from localhost through the repository’s controlled fixture server, which returned HTTP 200, `video/mp2t`, and 154,912 bytes.

The direct MPEG-TS result is **PARTIAL**. Fixture generation, container inspection, MIME, and byte transport passed. The Flutter/media_kit application did not produce a decoded-frame observation in this sandbox, so no MPEG-TS playback success is claimed.

## Web build

Flutter 3.47.0/Dart 3.13.0 produced a Web release bundle after protocol-aware models, provider integration, and diagnostics changes. The build result is **PASS** as an artifact/build status. It is not runtime playback evidence. Web RTSP, RTMP, RTP, UDP, and SRT remain explicitly unsupported in the backend resolver; Web HLS remains partial because the application decoded-frame path is not proven.

## Evidence files

| Evidence | Result | Meaning |
|---|---|---|
| `.tmp/mpegts-fixture/ffprobe.json` | PASS | Synthetic fixture container/codecs are valid |
| `build/protocol-mpegts-fixture.json` | PASS | Fixture generator assertions passed |
| `build/protocol-mpegts-response.ts` | PASS | Local transport returned bytes |
| `build/protocol-mpegts-server.log` | PASS | Local fixture server log |
| `build/protocol-web-build.log` | PASS | Flutter Web release artifact built |

No real IPTV credentials, commercial provider, or unauthorized service was used.
