# Release Pipeline

The repository’s release automation is designed to be reproducible and evidence-bound. A release is eligible only from a semantic version tag whose version matches `pubspec.yaml`; the pipeline then runs the reusable native build matrix, downloads the resulting artifacts, validates non-empty packages, generates checksums and a release manifest, and publishes a GitHub Release.

## Workflows

| Workflow | Trigger | Responsibility | Local status |
|---|---|---|---|
| `flutter-ci.yml` | Push to `main`, pull request | Format, analyze, test, Drift generated-code check, dependency evidence, secret scan | YAML/script validated; hosted run pending |
| `security.yml` | Push, pull request, weekly schedule, manual | CodeQL for C/C++ and JavaScript/TypeScript surfaces, dependency review, full-history Gitleaks | YAML/script validated; hosted run pending |
| `flutter-build.yml` | Push to `main` or `v*.*.*` tag, manual, reusable call | Android, iOS unsigned, Windows, macOS, Linux, Web builds | YAML/script validated; hosted native runs pending |
| `flutter-release.yml` | `v*.*.*` tag or manual tag input | Version gate, reusable build, artifact download, checksum/manifest generation, GitHub Release | YAML/script validated; no release claimed |

## Release command contract

```text
Update pubspec.yaml version to MAJOR.MINOR.PATCH
Run the local quality gate
Commit and push the version change
Create and push tag vMAJOR.MINOR.PATCH
Inspect all hosted CI, security, and build jobs
Inspect SHA256SUMS and release-manifest.json
Only then distribute artifacts
```

The helper `scripts/validate_artifacts.sh` is the single artifact-validation entry point. It rejects an empty artifact set, records byte sizes and SHA256 values, and writes a manifest containing the package version and source commit. The workflow does not create signing credentials, bypass failed checks, or claim signed iOS/macOS/Windows distribution when credentials are absent.

## Signing and publication limitations

The repository contains no private signing material. iOS is intentionally built with `--no-codesign`; Android, Windows, and macOS signing are not configured; notarization and store publication are not configured. Consequently, this migration may produce validation artifacts after hosted runs, but the final acceptance report must not describe a signed public release until the appropriate credentials, entitlements, notarization, and device/store checks are configured and evidenced.

## References

[1]: https://docs.github.com/en/actions/using-workflows/reusing-workflows "GitHub reusable workflows"
[2]: https://docs.github.com/en/actions/publishing-packages/publishing-java-packages-with-github-actions "GitHub Actions artifact and publishing concepts"
[3]: https://docs.flutter.dev/deployment "Flutter deployment documentation"
