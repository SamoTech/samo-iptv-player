# Phase 9 Release Platform Matrix

This matrix records release-engineering status only. It does not promote build or artifact evidence into runtime, device, or IPTV acceptance.

| Platform | Build | Artifact | Runtime | Signing | Store/publication | Distribution |
|---|---|---|---|---|---|---|
| Android | `BUILD_AVAILABLE` — hosted Flutter APK/AAB job | `RELEASE_ARTIFACT_AVAILABLE` after validation | `NOT_VERIFIED` — no runnable Android target in the environment | `BLOCKED_EXTERNAL` — no production keystore/secrets | `BLOCKED_EXTERNAL` — Play credentials and signed bundle unavailable | GitHub Release workflow prepared; no public release claimed |
| Web | `BUILD_AVAILABLE` — hosted Web job and Vercel source validation | `RELEASE_ARTIFACT_AVAILABLE` — Web archive in release pipeline | `VERIFIED` for deployment/bootstrap/HTTP headers/SPA only; `IPTV_PLAYBACK_VERIFIED` is not claimed | `NOT_APPLICABLE` | `AVAILABLE` through verified Vercel URL | `https://samo-iptv-player.vercel.app` |
| Windows | `BUILD_AVAILABLE` — hosted Windows release job | `RELEASE_ARTIFACT_AVAILABLE` — x64 ZIP | `NOT_VERIFIED` | `BLOCKED_EXTERNAL` — signing not configured | GitHub Release workflow prepared | x64 ZIP when a release is authorized |
| Linux | `BUILD_AVAILABLE` — hosted Linux release job | `RELEASE_ARTIFACT_AVAILABLE` — x64 tar.gz | `NOT_VERIFIED` for the release package; prior synthetic Linux media evidence remains separate | `BLOCKED_EXTERNAL` — signing not configured | GitHub Release workflow prepared | x64 tar.gz when a release is authorized |
| macOS | `BUILD_AVAILABLE` — hosted macOS release job | `RELEASE_ARTIFACT_AVAILABLE` — runner-architecture ZIP | `NOT_VERIFIED` | `BLOCKED_EXTERNAL` — unsigned/notarization unavailable | GitHub Release workflow prepared; no notarization claim | ZIP when a release is authorized |
| iOS | `BUILD_AVAILABLE` — hosted unsigned validation job | `UNSIGNED` validation ZIP | `NOT_VERIFIED` | `BLOCKED_EXTERNAL` — Apple signing/distribution credentials | `BLOCKED_EXTERNAL` — no App Store claim | Validation artifact only |

## Status vocabulary

`BUILD_AVAILABLE` means the build job completed for a verified checkpoint. `RELEASE_ARTIFACT_AVAILABLE` means a non-empty, correctly named package passed archive and checksum validation in the release pipeline. `RUNTIME_VERIFIED` is limited to the exact target and path tested. `UNSIGNED` and `BLOCKED_EXTERNAL` are explicit publication limitations. No row claims real IPTV playback, physical audio, or a store release.
