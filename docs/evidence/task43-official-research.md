# Task 43 Official Research Notes

## Sources consulted

1. Drift Web platform guide: https://drift.simonbinder.eu/platforms/web/
2. drift_flutter API documentation: https://pub.dev/documentation/drift_flutter/latest/
3. media_kit package documentation: https://pub.dev/packages/media_kit

## Findings

Drift’s official Web guide states that Flutter Web persistence requires a compatible `sqlite3.wasm` module and `drift_worker.dart.js` worker in the application `web/` directory, both obtained from the same compatible Drift release. The WASM file must be served with `Content-Type: application/wasm`. Drift selects browser storage implementations based on available APIs; depending on browser capabilities it may use OPFS, IndexedDB-backed workers, or fall back to less reliable/in-memory storage. Production browser verification must therefore inspect chosen implementation and missing features rather than infer persistence from a successful build.

The official `drift_flutter` documentation confirms that the native `driftDatabase` helper uses application documents storage on Android, iOS, macOS, Linux, and Windows, while Web support requires the downloaded WASM and worker assets.

The official media_kit package documentation lists video/audio support for Android, iOS, macOS, Windows, GNU/Linux, and modern Web browsers, requires `MediaKit.ensureInitialized()` before using the package, and requires explicit `Player.dispose()` cleanup. It documents player streams for playing, position, duration, buffering, tracks, completion, and errors. These package capabilities do not constitute application runtime evidence; controlled fixture playback and surface/lifecycle checks remain necessary.

## iptv-org public playlist test

Official sources consulted:

1. Repository README: https://github.com/iptv-org/iptv
2. Playlist index: https://raw.githubusercontent.com/iptv-org/iptv/master/PLAYLISTS.md
3. Public-category playlist: https://iptv-org.github.io/iptv/categories/public.m3u

The official README describes iptv-org as a collection of publicly available channel links, states that no video files are stored in the repository, and identifies the repository license as CC0. It also states that destination availability and rights are outside the repository’s control. Therefore the application treats the URL as an external test sample only, not as a bundled or guaranteed working channel catalogue.

At `2026-08-19T10:43:55Z`, the public-category playlist responded with HTTP 200, `audio/x-mpegurl`, 9,481 bounded bytes, and 38 `#EXTINF` entries. Five representative HLS endpoints were probed without downloading media bodies: two returned HTTP 200 with HLS content types, while three were HTTP 403 and marked geo-blocked in the playlist. This confirms the list is suitable for parser/transport/error-path testing, but not that every listed stream is globally playable.

Validation output is stored in `docs/evidence/iptv-org-public-validation.json`. The temporary full playlist snapshot used for parsing is not intended for product bundling; the stable sample reference is the official public-category URL.

## Expanded multi-list validation — 2026-08-19 UTC

The official iptv-org README identifies `https://iptv-org.github.io/iptv/index.m3u` as the main playlist and directs users to `PLAYLISTS.md` for split category, language, and country lists. The official playlist index exposes the URL families used below; counts and endpoint responses are time-dependent.

The bounded matrix validator checked nine official URLs: public, news, and weather categories; United Kingdom, United States, and Germany country lists; and English, French, and Spanish language lists. With a 2 MiB playlist cap and two `HEAD` probes per list, all nine playlist requests returned HTTP 200 and all nine parsed into entries. Parsed counts were 38, 942, 18, 314, 1,452, 294, 2,973, 459, and 2,235 respectively. Stream probes observed 200, 405, 403, 404, and bounded timeout outcomes depending on the external endpoint. These are request-level observations only; no media bodies or credentials were used, and no decoded-frame or universal HLS claim follows from them.

The complete machine-readable result is `docs/evidence/iptv-org-matrix-validation.json`, and the user-facing opt-in policy is `docs/SAMPLE_PLAYLISTS.md`. The application continues to store only external URLs rather than bundling the playlists.

Official sources:

- https://github.com/iptv-org/iptv
- https://raw.githubusercontent.com/iptv-org/iptv/master/PLAYLISTS.md
