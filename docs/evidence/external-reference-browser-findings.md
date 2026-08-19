# External IPTV Reference Inspection — Initial Official-Page Findings

## Official repositories opened

| Project | URL | Page evidence |
|---|---|---|
| Kiddac XStreamity | https://github.com/kiddac/XStreamity | Public Enigma2 Python/Shell plugin for official Xtream Codes IPTV playlists; README explicitly says users provide their own playlist details and the project contains no playlists/channels; visible tree contains `CONTROL`, `XStreamity/usr/lib/enigma2/python`, and `README.md`; 622 commits and 139 tags were visible. |
| Kiddac EStalker | https://github.com/kiddac/EStalker | Public Enigma2 Python/Shell IPTV Ministra/Stalker player; visible tree contains `CONTROL`, `EStalker/usr/lib/enigma2/python`, and `README.md`; 63 commits and 36 tags were visible. |
| IPTVnator | https://github.com/4gray/iptvnator | Public cross-platform Electron/Angular IPTV player and PWA. README describes M3U/M3U8 local/remote sources, Xtream Codes, Stalker/Ministra, XMLTV EPG, HLS.js/Video.js and optional embedded/external MPV/VLC/IINA playback, favorites/history, VOD/series, catch-up, and a Docker self-hosted PWA/backend with documented feature limitations. Visible tree includes `.changes`, `.claude`, `.codex/skills`, `.github`, `apps`, `docker`, `docs`, `libs`, `patches`, `spikes`, `tools`, `vendor`, configuration files, and `package.json`; 2,748 commits, 231 branches, 38 tags, 189 issues, and 18 pull requests were visible. |

## Initial boundaries

These pages are external references only. No code has been copied, no repository has been cloned, and no partnership or endorsement is implied. Full source-tree/API inspection and license/dependency review remain in progress and will be recorded in `docs/EXTERNAL_PROJECT_RESEARCH.md`.

## Issue-page findings

- EStalker’s official issues page showed two open issues, with issue creation restricted.
- XStreamity issue [#2](https://github.com/kiddac/XStreamity/issues/2) documents configuration-path handling, long-path UI overlap, and a JSON decode failure caused by extra data when writing/reading playlist state. This supports explicit persistence validation, safe path handling, and malformed-state tests rather than assuming configuration writes are reliable.
- IPTVnator issue [#1083](https://github.com/4gray/iptvnator/issues/1083) reports that an EPG embedded/available through the same source was not fetched by IPTVnator, showing that EPG discovery and XMLTV mapping are provider/source-specific and require explicit diagnostics.
- IPTVnator issue [#904](https://github.com/4gray/iptvnator/issues/904) explains that built-in players may fail on AC3 audio while VLC can play the same stream, confirming that codec/backend limitations must be reported as runtime boundaries rather than hidden as generic provider errors.
