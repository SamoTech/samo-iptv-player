# Flutter Platform Build Matrix

The repository contains generated Flutter runners for Android, iOS, Windows, macOS, Linux, and Web. A generated runner is not equivalent to a verified release target. Native evidence must come from the correct hosted runner and, for signed distribution, from the project’s configured signing credentials.

| Target | Hosted runner | Workflow command | Artifact/evidence | Current claim |
|---|---|---|---|---|
| Android | `ubuntu-latest` | `flutter build apk --release`, `flutter build appbundle --release` | APK/AAB uploaded and validated by hosted run `32203818788` | Build and artifact validation passed; runtime/device/signing pending |
| iOS | `macos-latest` | `flutter build ios --release --no-codesign` | Unsigned application validation archive | Unsigned compile validation only; signing and device validation pending |
| Windows | `windows-latest` | `flutter build windows --release` | `samo-iptv-player-windows-x64.zip`, validated by run `32203818788` | Build and artifact validation passed; runtime/signing pending |
| macOS | `macos-latest` | `flutter build macos --release` | `samo-iptv-player-macos-universal.zip`, validated by run `32203818788` | Build and artifact validation passed; runtime/signing/notarization pending |
| Linux | `ubuntu-latest` with GTK/Clang/CMake/Ninja/libmpv/libepoxy dependencies | `flutter build linux --release` | `samo-iptv-player-linux-x64.tar.xz`, validated by run `32203818788` | Build and artifact validation passed; runtime smoke pending |
| Web | `ubuntu-latest` | `flutter build web --release` | Web bundle and non-empty `flutter_bootstrap.js` check in run `32203818788` | Build and artifact validation passed; browser playback/persistence/CORS/runtime pending |
| Android TV | Android runner plus TV device/emulator evidence | Not yet implemented | D-pad/focus evidence required | Deferred pending feasibility |

## Build boundaries

The release workflow is intentionally reusable through the native build workflow. A tag must match `vMAJOR.MINOR.PATCH` and the tag version must match the `pubspec.yaml` version before publication. The release job downloads all matrix artifacts, validates non-empty packages, and writes `dist/SHA256SUMS` plus `dist/release-manifest.json`.

The current repository does not contain distribution certificates, provisioning profiles, notarization credentials, Windows signing certificates, or store credentials. The iOS workflow therefore builds with `--no-codesign`, and no signed-platform support is claimed. Release publication must remain blocked until signing configuration and hosted workflow evidence are available.

## Local evidence

The current Linux sandbox proves `flutter analyze`, 46 Flutter tests, `flutter build web --release`, and a non-empty Web bootstrap asset. Hosted run `32203818788` proves release compilation and non-empty packaged artifacts for Android/Web, Linux, Windows, macOS, and unsigned iOS, plus dependent checksum/manifest validation. It does not prove Android/iOS device behavior, native runtime playback, Web persistence, signing, notarization, or store publication. These limitations remain recorded in `MIGRATION_STATUS.json`.

## References

[1]: https://docs.flutter.dev/deployment "Flutter deployment documentation"
[2]: https://docs.flutter.dev/platform-integration/ios/building "Flutter iOS build documentation"
[3]: https://docs.flutter.dev/platform-integration/web/building "Flutter Web build documentation"
[4]: https://docs.github.com/en/actions/using-workflows/reusing-workflows "GitHub reusable workflows documentation"
