# Phase 9 Release Artifacts

The release workflow packages only intentionally named, non-empty artifacts. Each package is checked for the expected extension, archive integrity where applicable, SHA256, platform naming, version, source commit, and manifest consistency before publication.

| Platform | Artifact pattern | Architecture/status | Runtime/signing boundary |
|---|---|---|---|
| Android | `samo-iptv-player-android-release.apk` and `samo-iptv-player-android-release.aab` | Multi-ABI build output; release artifact available after hosted validation | Runtime unverified; production signing and Play publication blocked externally |
| Web | `samo-iptv-player-web-release.tar.gz` | Web archive | Web deployment/bootstrap verified separately; IPTV runtime not claimed |
| Windows | `samo-iptv-player-windows-x64.zip` | x64 ZIP | Runtime and signing unverified |
| Linux | `samo-iptv-player-linux-x64.tar.gz` | x64 tar.gz | Runtime for this release artifact unverified; prior synthetic Linux evidence is separate |
| macOS | `samo-iptv-player-macos-arm64.zip` or `samo-iptv-player-macos-x64.zip` | Runner architecture is encoded in the filename | Unsigned/notarization blocked externally |
| iOS | `samo-iptv-player-ios-unsigned-validation.zip` | Unsigned iPhoneOS validation artifact | App Store/installable production IPA not claimed |

The validator writes `SHA256SUMS.txt`, an alias `SHA256SUMS`, and `release-manifest.json`. The repository-level `docs/evidence/RELEASE_MANIFEST.json` is intentionally `NOT_PUBLISHED` until an actual authorized GitHub Release exists; it must not contain fabricated release URLs or download URLs.

No public production release has been created in this Phase 9 checkpoint. A release tag must pass local quality, security, artifact validation, and hosted gates before the workflow’s `publish` input is enabled.
