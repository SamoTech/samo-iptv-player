# Platform Support Matrix

This matrix describes the target state and current evidence boundary. A platform is not supported merely because Flutter officially targets it or because a binary compiles. Each lifecycle state is tracked independently.

| Platform | Build | Test | Artifact | Distribution | Status |
|---|---|---|---|---|---|
| Android | Planned on Ubuntu GitHub runner with pinned Flutter/Android toolchain | Planned: unit/widget plus controlled integration/emulator checks where feasible | APK and AAB planned; signing detected from secrets | Play publication requires configured credentials | Not started |
| iOS | Planned on macOS GitHub runner | Planned: unit/widget and simulator/platform checks where feasible | Archive/IPA when signing prerequisites exist | App Store distribution requires Apple credentials | Not started |
| Windows | Planned on Windows GitHub runner | Planned: native smoke tests where runner permits | Portable ZIP and installer/package format to be selected after validation | Store publication requires Microsoft credentials | Not started |
| macOS | Planned on macOS GitHub runner | Planned: native smoke tests where runner permits | App plus ZIP/DMG as validated | Notarization and distribution require Apple credentials | Not started |
| Linux | Planned on Ubuntu GitHub runner | Planned: unit/widget and package smoke checks | Reliable x64 package format to be selected; ARM64 only if runner/toolchain evidence supports it | Repository artifact release is feasible; store publication requires account | Not started |
| Web | Planned on Ubuntu GitHub runner | Planned: Web build, generated asset checks, browser-compatible tests where feasible | Static Web bundle | GitHub Pages or another repository-native deployment mechanism | Not started |
| Android TV | Feasibility depends on Android target and actual focus/D-pad behavior | Requires TV-oriented focus/remote evidence | APK/AAB only after TV behavior passes | TV distribution requires configured credentials | Deferred pending feasibility |

## Evidence rules

`Build` means the target compiles on the correct hosted runner. `Test` means relevant automated tests and platform smoke checks pass. `Artifact` means a non-empty, structurally valid package exists. `Distribution` means the artifact can be made available through the configured repository-native or platform channel. Signing and store publication are external-credential-dependent and must never be claimed without evidence.

## Current baseline

The target repository is newly created and contains the migration documentation only; no Flutter target has been generated. The current sandbox is Linux x86_64 and does not have `flutter` or `dart` installed. Therefore every row remains unverified. The first implementation gate is a pinned Flutter SDK and a successful six-target project bootstrap.

## Target architecture constraints

Windows and macOS/iOS builds must use their native hosted runners. Linux must not be used to fake Apple or Windows-native build evidence. Web playback must be independent from native playback plugins and must document browser codec, CORS, autoplay, and provider limitations. Android TV support requires actual focus/D-pad behavior, not merely APK installation.

## References

[1]: https://docs.flutter.dev/reference/supported-platforms "Flutter supported deployment platforms"
[2]: https://docs.github.com/en/actions/using-github-hosted-runners/about-github-hosted-runners "GitHub-hosted runners"
