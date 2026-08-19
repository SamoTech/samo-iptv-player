# Official HLS Fixture and Playback Research

## Sources consulted on 2026-08-19

| Source | Relevant guidance recorded |
|---|---|
| [FFmpeg Formats Documentation](https://ffmpeg.org/ffmpeg-formats.html) | The official formats documentation describes the HLS muxer and its segmentation options, including playlist/segment generation and `hls_segment_filename`. The controlled fixture should be generated locally with explicit bounded duration, segment time, and deterministic output paths. |
| [RFC 8216 — HTTP Live Streaming](https://datatracker.ietf.org/doc/html/rfc8216) | A playlist is either a Media Playlist or Master Playlist. Playlists must be identifiable by `.m3u8`/`.m3u` or HLS MIME (`application/vnd.apple.mpegurl` or `audio/mpegurl`); a Media Playlist lists segments, and a client must download and play those segments sequentially. HTTP 200 or a parsed manifest is not decoded-frame evidence. Media segments must carry a decodable continuation and initialization requirements must be satisfied. |
| [media_kit repository and usage guidance](https://github.com/media-kit/media-kit) | `media_kit`, `media_kit_video`, and `media_kit_libs_video` form the video playback stack; `MediaKit.ensureInitialized()` is required, a `Player` opens a `Media`, and video is rendered through `VideoController`/`Video`. The repository advertises broad platform/codec support but does not replace this project’s controlled Web/native decoded-frame acceptance requirement. |

## Engineering boundary

The fixture will be generated only from locally created synthetic media and served from a controlled local origin. The acceptance stages are recorded separately: fixture generation, HTTP response/MIME, manifest parse, variant/segment fetch, demux/decode, and a verified decoded frame. Buffering, an opened player surface, parser success, and HTTP 200 are not sufficient to close the HLS task.
