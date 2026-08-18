# Flutter Feature Parity Matrix

This matrix is the initial contract extracted from the executable Python application, its tests, and its documented evidence. `Planned` means the Flutter implementation has not yet been verified. `Deferred` is an intentional evidence-boundary decision, not an omitted requirement. The matrix must be updated after every implementation phase and must not be marked complete before the parity gate.

| Feature | Existing implementation | Existing evidence | Flutter implementation | Platform | Test | Status |
|---|---|---|---|---|---|---|
| Provider registration | Application registration use cases, registry, provider dialogs, SQLite metadata, OS keyring | Registration/lifecycle tests and README capability table | Riverpod provider application controller covers register/remove/switch/validate/health/capabilities with stale-result guards; persisted registration/use cases remain | All | Unit, widget, integration | In progress |
| M3U/M3U8 provider | M3U adapter/source loader and extended parser; bounded M3U8 metadata parsing | M3U parser/adapter tests; README provider matrix | M3U parser/source mapper plus structured HLS master/media parser for variants, bandwidth, resolution, codecs, segments, relative URLs, sequence, and target duration; playback integration remains | All | Parser fixtures, integration | In progress |
| Xtream Codes | Authentication, account/server metadata, live/VOD/Series/episode/EPG, artwork metadata, playback resolution | Xtream API/request/translator/adapter tests and synthetic fixtures | Typed synthetic-transport adapter with account/server metadata plus Riverpod catalogue state for canonical live/VOD/Series/EPG/search; persistence, favorites/history, and playback dispatch remain | All | Synthetic transport, mapping, integration | In progress |
| MAG/Stalker | Bounded handshake/session/protocol profiles, live catalogue, EPG, search, stream resolution | MAG protocol, session, stream, integration, and laboratory tests | Evidence-bounded adapter and deterministic lab with live/auth/EPG/resolution; production portal compatibility remains unverified | All | Protocol fixtures, failure paths | In progress |
| Ministra compatibility | Research/laboratory documentation only | `MINISTRA_COMPATIBILITY_ASSESSMENT.md` and related notes | Separate adapter only after authorized contract evidence | All | Authorized fixtures required | Deferred |
| Trusted provider plugins | Explicit local Python plugin loader with identity/API/namespace validation | Plugin loader and SDK tests | Evaluate a signed/trusted local Dart plugin boundary; no remote marketplace | Desktop initially | Contract/security tests | Planned |
| Provider validation/health | Provider health use case and typed failures | Health/registration/application tests | Typed validation and health checks with sanitized diagnostics | All | Unit, widget, integration | Planned |
| Credentials/sessions/tokens/MAC | OS keyring credentials, volatile adapter sessions, sensitive MAC/token handling | Keyring, provider, security logging tests | Credential/session ports, volatile test stores, domain redaction; native secure-storage adapter remains pending | All | Secure-storage canaries | In progress |
| User-Agent/Referer/headers | M3U and provider transport metadata at infrastructure boundary | M3U adapter/transport tests | Typed transport metadata without exposing secrets to UI/logs | All | Parser/adapter/security tests | Planned |
| Cookies | Existing boundary is limited and does not promise arbitrary cookie propagation | README/provider limitation notes | Support only where adapter contract and secure storage prove safe | All | Security/adapter tests | Deferred pending evidence |
| Live TV/channels | Canonical channel/category models and Qt channel browser | Domain/application/presentation tests | Responsive channel catalogue and player dispatch | All | Unit, widget, integration | Planned |
| Categories/groups | Provider category discovery and local filtering | Category/provider tests and UI evidence | Provider-scoped categories and local filtering/sorting | All | Unit, widget | Planned |
| Movies/VOD | Xtream Movie records/details, local search/category/sort, playback target | VOD/Series application, translator, presentation tests | Movie catalogue/details and eligible playback | All | Mapping, widget, integration | Planned |
| Series/seasons/episodes | Xtream Series → Season → Episode discovery and playback | Series/application/translator/presentation tests | Series navigation, season/episode details, playback | All | Mapping, widget, integration | Planned |
| EPG | Xtream/MAG EPG plus bounded local XMLTV mapping/refresh | XMLTV parser/service/repository and provider tests | Xtream/MAG mappings, Riverpod catalogue EPG loading, and bounded XMLTV local-file parser; repository refresh/cache/current-next UI state remain | All | Parser, repository, widget | In progress |
| Favorites | SQLite repository, provider-scoped IDs, presentation actions | Favorite repository/application tests | Cross-platform repository and library UI | All | Repository, widget, integration | Planned |
| History/resume | SQLite history with progress/completion for supported non-live content | History/player/application tests | Typed history, safe progress and resume policy | All | Repository, playback integration | Planned |
| Search/filter/sort | Local search and filters over loaded canonical snapshots | Application and presentation tests | Indexed/local search with bounded rendering and provider scope | All | Unit, widget, performance | Planned |
| Artwork/metadata | Optional bounded artwork loader with TTL/LRU/byte limits and metadata translation | Artwork/translator/presentation tests | Platform cache port and safe metadata/artwork loading | All | Loader, widget, performance | Planned |
| Smart Import | Paste → Detect → Review → Validate → Add dialog workflow | Smart Import application/presentation tests and audit documentation | Multi-stage adaptive workflow; not a plain text field | All | Unit, widget, integration | Planned |
| Playback control | `PlayerPort`/libVLC play, pause, resume, stop, fullscreen, seek/volume/tracks in current hardening | Player/application/presentation tests; libVLC evidence | Provider-resolved `PlaybackController` state machine and platform `PlaybackEngine` port; no backend claimed | Android, iOS, Windows, macOS, Linux, Web | State, platform, integration | In progress |
| Buffering/errors/recovery | Typed player state and bounded live EOF/recovery policy | Player state/recovery tests and runtime audit | Typed buffering/error/recovery state with platform semantics | All | State, controlled media | Planned |
| Native video surface | Qt native VLC video surface | Presentation/VLC tests | Native Flutter platform surface where backend supports it | Native platforms | Platform smoke | Planned |
| Subtitles | Guarded local SRT, ASS, SSA, VTT attachment | Local subtitle/application tests | Subtitle abstraction and backend capability negotiation | Native first | Parser/platform tests | Planned |
| Local MPEG-TS recording | libVLC duplicate-output recording | Recording/application tests | Recording capability only where backend and platform permit | Native | Controlled media tests | Planned |
| File system/storage | Python path/config helpers and platform-specific packaging assumptions | Configuration/packaging tests | Platform storage abstraction for data/cache/db/logs/exports/recordings/settings | All | Unit/integration | Planned |
| Secure logging | Central pre-logger redaction and canary tests | Security logging tests and CodeQL remediation audit | Central `SafeLogger` redaction and canary tests; CodeQL/secret scanning workflow remains | All | Security canary, CodeQL | In progress |
| Desktop shell | PySide6 shell, theme, provider context, keyboard shortcuts, resizable UI | Presentation tests and Windows acceptance docs | Adaptive desktop shell with keyboard/mouse/fullscreen | Windows, macOS, Linux | Widget/platform | Planned |
| Mobile UI | No current mobile implementation | Migration requirement only | Phone/tablet responsive navigation, lifecycle, safe areas, touch | Android, iOS | Widget/integration | Planned |
| TV UI | No current TV implementation | Feasibility requirement only | D-pad/focus-first navigation only if platform evidence supports it | Android TV | Focus/widget | Deferred pending feasibility |
| Web UI/playback | No current Web implementation | Migration requirement and browser constraint | Browser-specific shell and HTML5-compatible playback boundary | Web | Web build/asset tests | Planned |
| Accessibility | Existing Qt semantics are not a Flutter parity target | Migration requirement | Semantics, contrast, focus, keyboard, scalable text, accessible forms | All | Widget/accessibility | Planned |
| Persistence migrations | SQLite schema migrations for provider/history/library changes | SQLite lifecycle/repository tests | Versioned migration and transactional contract harness with rollback tests; production database backend remains | All | Migration/integration | In progress |
| CI/CD | Python CI, CodeQL, Windows packaging/acceptance workflows | Existing `.github/workflows` inventory | Workflow requirements documented; no Flutter CI/security/build/release workflows exist yet | GitHub Actions | Workflow validation | Planned |
| Versioning/release | Python version resolution and Windows release artifacts | Version/release tests and README evidence | Deterministic semantic version/build metadata and release manifests | GitHub Actions | Script/workflow tests | Planned |
| Artifacts/distribution | Windows x64 portable EXE and SHA256 manifest | Published release and exact-release acceptance evidence | APK/AAB, iOS archive/IPA when signed, desktop packages, Web bundle, checksums | Platform-specific | Artifact validation | Planned |

## Criticality classification

| Classification | Features |
|---|---|
| **Critical** | Project bootstrap, domain contracts, provider registry, M3U, Xtream live path, secure credentials, persistence, playback abstraction, responsive shell, unit/widget tests, CI analysis/tests, security gates, reproducible build validation |
| **Important** | MAG/Stalker live path, XMLTV/EPG, VOD/Series, favorites/history/resume, subtitles, recording, native surfaces, platform build matrix, release manifests, desktop/mobile lifecycle, Web adaptation |
| **Optional** | Trusted plugin extensibility, artwork optimization, TV-specific UX, installer variants, ARM64 packages, artifact attestations, store publication automation |
| **Deferred** | Ministra production compatibility, unauthorized/unknown provider support, catch-up/archive without verified contract, remote plugin marketplace, universal browser codec support, distribution claims without credentials |

## Gate rule

A row may move to `Verified` only when its Flutter implementation, tests, security boundary, and platform evidence exist. Compilation alone is insufficient. The final matrix must include exact commands, workflow runs, artifact names, and explicit external prerequisites.

## References

[1]: https://github.com/SamoTech/samotech-iptv-player "Existing implementation and evidence repository"
[2]: https://docs.flutter.dev/platform-integration "Flutter platform integration documentation"
