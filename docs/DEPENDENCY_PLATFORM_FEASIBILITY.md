# Dependency and Platform Feasibility Analysis

## Decision boundary

This document records feasibility findings before Flutter code is introduced. It separates **buildable**, **testable**, **packageable**, **signable**, **releasable**, and **store-publishable** states. It does not treat a package's marketing claims or a successful compile as production support.

## Toolchain baseline

The required target is a genuine Flutter project using a current stable Flutter release with a reproducible version policy. The current execution environment was checked before bootstrap:

| Tool | Evidence | Impact |
|---|---|---|
| Flutter | `flutter: command not found` | Local Flutter project generation and Flutter verification are blocked in this sandbox |
| Dart | `dart: command not found` | Dart formatting, analysis, and tests are blocked locally |
| Python | `Python 3.12.3` | Existing Python source remains inspectable, but Python is not the target runtime |
| Git | `git version 2.43.0` | Repository authoring and evidence commits are available |
| Runner | Linux x86_64 | Native Windows/macOS/iOS builds cannot be performed locally |

The bootstrap must therefore be performed using a controlled Flutter SDK installation or a GitHub-hosted runner. No Flutter source or build result is claimed until the generated project passes the target checks.

## Candidate dependency areas

| Area | Candidate direction | Feasibility risk | Required evidence before adoption |
|---|---|---|---|
| State management | Riverpod or Bloc; choose one after scaffold review | Multiple systems would increase lifecycle and test complexity | Package maintenance, platform support, async/cancellation behavior, unit tests |
| HTTP | Dart `http` or a mature client | Headers, cookies, timeouts, cancellation, and sensitive URL handling | Adapter tests, URL validation, sanitized logging |
| Persistence | Drift/SQLite or another mature cross-platform solution | Native binaries and platform support vary | Migration tests on supported targets, license and maintenance review |
| Secure storage | Platform keychain/keystore/keyring plugin | Linux fallback and desktop behavior need explicit proof | Synthetic credential tests, no plaintext persistence, platform smoke |
| Playback | Platform-specific backend behind `PlaybackEngine` | IPTV transports, subtitles, surfaces, Web CORS/codecs, native dependencies, licensing | Controlled media fixtures and per-platform runtime validation |
| File system | Platform path provider plus repository-owned storage port | Mobile sandbox and desktop path differences | Path/security tests and platform checks |
| Window/desktop integration | Minimal desktop plugin only where required | Native APIs and platform drift | Desktop runner build and interaction smoke |
| Web interop | HTML5 video/JavaScript interop only where necessary | CORS, codecs, autoplay, browser policy, provider behavior | Web asset/build checks and documented limitations |

No package is approved solely because it is familiar. The final dependency register must include maintenance status, platform support, license, security history, native dependencies, compatibility, and release frequency, with special scrutiny for media, secure storage, database, filesystem, windowing, and networking packages.

## Playback feasibility

A single backend must not be forced across every platform without evidence. The abstraction must allow native implementations for Android/iOS, a validated desktop strategy for Windows/macOS/Linux, and a Web-specific HTML5/browser path. The current Python/libVLC implementation proves behavior for the existing desktop application only; it does not prove that a Flutter libVLC package is the correct solution for every target.

The playback selection gate requires: load, play, pause, resume, stop, seek where supported, volume, fullscreen, buffering, typed state, error, stream metadata, subtitles, lifecycle, cleanup, and controlled media fixtures. Stream transport support remains provider- and backend-specific. Web will explicitly distinguish application restrictions, browser restrictions, and provider restrictions.

## Platform feasibility matrix

| Platform | Buildable | Testable in CI | Packageable | Signable | Releasable without external account | Store-publishable |
|---|---|---|---|---|---|---|
| Android | Yes with Android runner/toolchain | Yes, emulator or controlled tests as feasible | APK/AAB | Requires Android keystore for release | Unsigned/debug artifacts only | Requires Play credentials |
| iOS | Yes on macOS runner | Limited by simulator/device and media backend | Archive/IPA when configured | Requires Apple certificates/profiles | Unsigned validation only | Requires App Store Connect credentials |
| Windows | Yes on Windows runner | Yes with native smoke where runner permits | ZIP/installer/MSIX as chosen | Requires Windows certificate for signed distribution | Unsigned portable artifact | Requires Store credentials for Store publication |
| macOS | Yes on macOS runner | Yes with native smoke where runner permits | App/ZIP/DMG as chosen | Requires signing identity; notarization needs Apple credentials | Unsigned package only | Requires distribution account/credentials |
| Linux | Yes on Ubuntu runner | Yes for build/smoke scope | tar.gz/AppImage/deb as selected | Usually package-signing/distribution dependent | Yes for repository artifacts | Requires relevant distribution account |
| Web | Yes on Ubuntu runner | Yes for build/assets and browser checks where available | Static Web bundle | Not generally app-signing dependent | Yes via repository-native hosting | Hosting/account configuration may be required |
| Android TV | Same Android build base, but not automatically UX support | Requires focus/remote-oriented tests and device/emulator evidence | APK/AAB | Same Android requirements | Only if TV behavior passes evidence gate | Requires TV distribution credentials |

## Native integration requirements

The Flutter project must isolate native integration behind ports and platform implementations. Native code is technically necessary for at least secure credential stores, media surfaces/backends, lifecycle/orientation behavior, desktop window conventions, and potentially recording/subtitle handling. Platform channels and plugin APIs must not leak into domain models or generic widgets.

## Licensing and supply chain

The original project is MIT. Every Flutter dependency must be reviewed for a compatible license and native licensing implications before adoption. Media engines are especially sensitive because their codec/runtime licenses and distribution model may differ from the application license. The repository must generate `THIRD_PARTY_LICENSES.md` when dependencies are selected and must not introduce GPL-only components without an explicit distribution decision.

## External prerequisites

Build automation can be implemented without secrets, but signed and store-published releases cannot. The future workflow must detect missing credentials and emit a machine-readable prerequisite report rather than silently skipping or fabricating success. Required credential categories are documented in the specification and will be captured in `docs/RELEASE_SECRETS.md` during the release-pipeline phase.

## Feasibility conclusion

The architecture and CI plan are feasible, but **local Flutter bootstrap is presently blocked by the missing Flutter/Dart SDK**. This blocker does not affect the completed audit and planning tasks. The next actionable step is to obtain a pinned stable Flutter SDK—preferably through CI setup or an approved local installation—then generate the six-target project and run the complete bootstrap verification loop.

## References

[1]: https://docs.flutter.dev/install "Flutter installation documentation"
[2]: https://docs.flutter.dev/reference/supported-platforms "Flutter supported deployment platforms"
[3]: https://docs.flutter.dev/deployment "Flutter deployment documentation"
