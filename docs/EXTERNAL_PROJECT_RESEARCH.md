# External IPTV Project Research

## Scope and method

This report records a read-only inspection of the official public GitHub repositories requested by the user. The repositories were **not cloned**, no external project code was executed, and no source was copied into SamoTech IPTV Player. The inspection used official GitHub repository pages, official issue pages, the public GitHub API, and temporary source archives stored outside the repository. Every file in each archive was inventoried; all UTF-8 text files were identified, and protocol, playback, persistence, lifecycle, security, test, documentation, and license paths were reviewed in detail.

| Project | Official repository | Branch inspected | Files inventoried | Text files identified | Repository license metadata |
|---|---|---:|---:|---:|---|
| Kiddac EStalker | [kiddac/EStalker][1] | `master` | 496 | 176 | No SPDX/license file declared by GitHub metadata |
| Kiddac XStreamity | [kiddac/XStreamity][2] | `master` | 615 | 258 | No SPDX/license file declared by GitHub metadata |
| IPTVnator | [4gray/iptvnator][3] | `master` | 3,227 | 3,061 | MIT; repository includes `LICENSE.md` |

The external projects are references, not dependencies. Their implementation details do not establish feature parity for SamoTech IPTV Player, and no provider credentials, playlists, or unauthorized services were used.

## Executive comparison

| Dimension | EStalker | XStreamity | IPTVnator | Safe SamoTech takeaway |
|---|---|---|---|---|
| Primary platform | Enigma2 receiver plugin | Enigma2 receiver plugin | Electron desktop plus installable PWA | Preserve a Flutter domain/application boundary and make platform engines explicit rather than hiding runtime differences. |
| Main protocols | Ministra/Stalker portal | Xtream Codes; catch-up and VOD/series flows are represented in the source tree | M3U/M3U8, Xtream Codes, Stalker/Ministra, XMLTV | Keep protocol-specific adapters and capability-aware UI; do not collapse Xtream and Stalker into one untyped client. |
| Playback | Enigma2-native player integration with stream/player screens | Enigma2 player, catch-up player, VOD player, and download manager modules | HTML5/HLS.js/Video.js, optional unified controls, external MPV/VLC/IINA, experimental embedded MPV | Treat backend and codec/platform support as runtime evidence boundaries; expose retry/error/backend limitations. |
| Persistence | Enigma2 filesystem/config and JSON-oriented plugin state | Enigma2 filesystem/config, playlist JSON, EPG/cache paths | SQLite/Drizzle, IndexedDB-related libraries, database workers, favorites/history/playback-position operations | Use transactional persistence, provider-scoped identity, atomic replacement, migration tests, and explicit Web asset/runtime verification. |
| EPG | Stalker/Ministra portal data and receiver UI flows | Live/catch-up/EPG-oriented screens and cache paths | XMLTV source and EPG database/worker paths | Keep XMLTV mapping, provider EPG mapping, timezone behavior, cache, current/next, and fallback diagnostics explicit. |
| Cross-platform strategy | Receiver-specific | Receiver-specific | Electron/PWA with desktop-native player options | Build success, browser runtime, native runtime, device smoke, and release must remain separate statuses. |
| License signal | No declared SPDX/license file found | No declared SPDX/license file found | MIT | Do not reuse code from the Kiddac projects without confirmed license terms; review MIT-compatible reuse separately and prefer independent implementation. |

## Kiddac EStalker inspection

The official repository describes EStalker as an “Enigma2 - IPTV Ministra stalker player.” Its visible structure is intentionally receiver-oriented: `CONTROL`, the `EStalker/usr/lib/enigma2/python` plugin tree, skins, and `README.md`. The archive contained 496 files, including 176 UTF-8 text files. The Python source tree includes modules for portal menus, live categories/channels, VOD/categories, a stream player, settings/playlists, user information, utilities, and skin XML. The repository page showed a public project with open issues and pull requests, but GitHub reported no declared license metadata or license file.

The implementation pattern is useful as a compatibility reference rather than a direct portability target. Stalker/Ministra behavior is spread across portal/session-facing modules, catalogue screens, VOD/live navigation, stream-player code, and receiver-specific UI/skin definitions. That separation reinforces the requirement that portal authentication, catalogue retrieval, stream resolution, and playback dispatch remain separate application contracts in SamoTech’s Flutter architecture.

The official EStalker issues page showed two open issues and restricted issue creation.[4] The limited issue surface means its repository code and release history are more informative than issue volume, but it also means that missing issue discussion must not be interpreted as proof of broad production compatibility.

## Kiddac XStreamity inspection

The official repository describes XStreamity as an Enigma2 plugin for playing official Xtream Codes IPTV playlists and explicitly states that playlists and channels are not bundled; users enter their own playlist details.[2] The visible repository structure contains `CONTROL`, `XStreamity/usr/lib/enigma2/python`, and `README.md`. The archive contained 615 files, including 258 UTF-8 text files. The Python tree includes playlist/menu handling, server/account information, live and channel menus, VOD and series flows, catch-up and catch-up player modules, live/VOD players, download manager code, settings, EPG-related files, and Enigma2 keymaps/skins.

The most useful architectural signal is the protocol-to-screen decomposition: playlist/account state is established first, then live/VOD/series/catch-up views resolve provider content and dispatch to specialized player or download paths. SamoTech should preserve the same separation in typed Flutter contracts, while avoiding Enigma2-specific assumptions about navigation, input, filesystem paths, and playback APIs.

XStreamity issue [#2][5] documents a configuration-path request, long-path UI overlap, and a JSON decode failure caused by extra data when reading playlist state. This is directly relevant to SamoTech’s persistence requirements: configuration location, malformed persisted state, long provider names, atomic writes, and recovery must be tested rather than assumed. It also supports keeping provider identity and credentials separate from ordinary presentation state.

No license metadata or license file was declared for XStreamity in the inspected official repository metadata. Therefore, the research yields patterns and behavioral observations only; no XStreamity code may be copied into SamoTech’s repository without a later confirmed license review and explicit approval.

## IPTVnator inspection

The official IPTVnator README describes a cross-platform open-source IPTV player built with Electron and Angular. It supports local and remote M3U/M3U8 sources, Xtream Codes, Stalker/Ministra, XMLTV EPG, per-playlist User-Agent configuration, favorites, history, catch-up, VOD/series, search, and multiple playback backends.[3] Its source archive contained 3,227 files, including 3,061 UTF-8 text files. The repository includes a large monorepo structure spanning `apps`, `libs`, `docker`, `docs`, `tools`, `spikes`, `vendor`, and test/e2e/performance paths.

The package manifest shows a deliberate separation of desktop/web/backend concerns. Relevant dependencies include `hls.js`, `video.js`, `mpegts.js`, `shaka-player`, `epg-parser`, `iptv-playlist-parser`, `better-sqlite3`, `drizzle-orm`, `ngx-indexed-db`, `rxjs`, and Electron tooling. The source tree contains protocol/event modules for Xtream and Stalker, M3U/playlist import and refresh events, XMLTV/EPG workers, database operations for playlists/categories/content/favorites/recently viewed/playback positions, playback services, external-player session registries, and embedded-mpv validation/runtime code. It also contains extensive unit, integration, E2E, and performance tests.

The most valuable transferable patterns are explicit worker boundaries for large imports and EPG parsing, cancellation/supersession of stale provider requests, database operations separated from UI components, source-specific portal events, playback-session registries, and runtime diagnostics for embedded/native media components. These patterns align with SamoTech’s existing Clean Architecture and Riverpod application boundaries, but they do not prove that the same backend choices or feature set are suitable for Flutter targets.

IPTVnator’s official issue history documents important limitations that should be treated as design evidence rather than defects to hide. Issue [#1083][6] reports that EPG available through a source was not fetched, showing that EPG discovery and provider mapping are source-specific. Issue [#904][7] explains that built-in playback can fail for AC3 audio while VLC succeeds, showing why codec/backend limitations and external-player fallback must be explicit in runtime diagnostics. The repository’s README also distinguishes desktop-only features from the self-hosted PWA: embedded MPV, managed external players, download manager, and Electron remote-control features are not available in the PWA.[3]

The repository declares the MIT license. MIT permits reuse subject to its notice conditions, but SamoTech is not reusing IPTVnator code in this milestone. Any future reuse of a specific MIT-licensed component would require a separate dependency/security/license review, attribution, compatibility analysis, and hosted verification.

## Cross-project technical findings

### Protocol and provider compatibility

All three projects reinforce that IPTV sources are heterogeneous. Xtream Codes uses account/server/catalogue flows, Stalker/Ministra uses portal/session/token and stream-resolution flows, and M3U/M3U8 sources require playlist parsing and source refresh behavior. The SamoTech implementation should therefore continue using typed provider capabilities and protocol-specific adapters. A reference project supporting a feature does not justify claiming that feature for all providers.

### Playback and lifecycle

The projects show several playback classes: receiver-native playback, browser media elements, HLS/MPEG-TS libraries, external players, and embedded native MPV. Their issue histories also show codec and backend divergence. SamoTech must preserve the actual path `provider → resolver → PlaybackController → PlaybackEngine → surface` and record **BUILD VERIFIED**, **RUNTIME VERIFIED**, **DEVICE VERIFIED**, and **RELEASE VERIFIED** separately. Compilation or a responsive shell cannot substitute for playback evidence.

### Persistence and stale-result protection

The reference code and issue history point to recurring failure modes: malformed JSON/configuration, stale asynchronous catalogue requests, EPG fallback mismatches, path/long-name presentation issues, and lifecycle cancellation. The SamoTech provider generation guard, active-provider generation, atomic provider update, explicit deactivation, bounded transports, and Drift contracts are appropriate foundations. The next product work must extend these protections to catalogue loading, EPG refresh, playback dispatch, favorites/history, and Web reload behavior.

### Security and licensing

The external repositories show why credentials must not leak through redirects, logs, raw URLs, provider-controlled error text, or ordinary persistence. The current SamoTech security boundary remains authoritative: no real credentials or unauthorized services, redaction before logging, safe URL validation, protocol-specific session contracts, and hosted CodeQL/Gitleaks/dependency checks. The absence of a declared license in the two Kiddac repositories is a hard no-copy boundary; IPTVnator’s MIT license is an attribution obligation, not an instruction to import code.

## Safe improvements for SamoTech IPTV Player

| Improvement | Source signal | SamoTech action | Status |
|---|---|---|---|
| Provider-specific capability forms and lifecycle | EStalker/XStreamity separate portal/account/catalogue/player flows | Continue capability-aware setup and provider-manager actions with typed application ports | Open; provider-manager UI pending |
| Robust persisted provider configuration | XStreamity issue #2 reports path and malformed JSON problems | Add malformed-state, long-name, atomic-write, recovery, and provider-isolation tests | Partially covered; persistence UI/runtime pending |
| EPG diagnostics and fallback | IPTVnator issue #1083 and EStalker/XStreamity EPG paths | Track source URL/mapping/cache/timezone/fallback reason without exposing credentials | Open; EPG product integration pending |
| Backend/codec diagnostics | IPTVnator issue #904 and multiple player backends | Surface typed playback backend/codec errors and authorized retry/fallback evidence | Open; runtime playback pending |
| Worker/cancellation boundaries | IPTVnator worker/events/performance/test structure | Extend stale-generation/cancellation handling to catalogue, EPG, and playback lifecycle | Provider race guard verified; product surfaces pending |
| Platform capability matrix | IPTVnator desktop/PWA feature split | Keep platform runtime/device/release matrix explicit and do not claim unavailable features | In progress; device smoke pending |

## Attribution and reuse statement

SamoTech IPTV Player is an independent Flutter migration and does not contain copied code from Kiddac’s EStalker or XStreamity repositories or from IPTVnator. The repositories were reviewed for protocol behavior, lifecycle failure modes, playback/backend boundaries, persistence patterns, testing ideas, and cross-platform constraints. Kiddac’s projects are acknowledged as references without implying partnership or endorsement. IPTVnator is acknowledged as an MIT-licensed reference project; no IPTVnator code is reused in this milestone.

## References

[1]: https://github.com/kiddac/EStalker "Kiddac EStalker official repository"
[2]: https://github.com/kiddac/XStreamity "Kiddac XStreamity official repository"
[3]: https://github.com/4gray/iptvnator "IPTVnator official repository and README"
[4]: https://github.com/kiddac/EStalker/issues "Kiddac EStalker official issues"
[5]: https://github.com/kiddac/XStreamity/issues/2 "XStreamity issue #2: configuration paths and malformed JSON state"
[6]: https://github.com/4gray/iptvnator/issues/1083 "IPTVnator issue #1083: source-provided EPG not fetched"
[7]: https://github.com/4gray/iptvnator/issues/904 "IPTVnator issue #904: AC3 audio backend limitation"
[8]: https://github.com/4gray/iptvnator/blob/master/LICENSE.md "IPTVnator MIT license"
