# Flutter Security Review

This review records the security controls implemented during the Python/PySide6 to Flutter migration. It is an evidence-bound review, not a claim that every provider, platform, or release configuration has been penetration-tested.

## Verified controls

| Area | Current control | Evidence | Status |
|---|---|---|---|
| Provider URL boundary | Provider validation accepts only HTTP(S) endpoints; local source rules are isolated to source adapters. | `lib/application/provider_application.dart`, provider and M3U tests | Verified initial boundary |
| HLS URL handling | Structured manifest parsing resolves relative URLs and preserves scheme/header boundaries without logging secrets. | `lib/infrastructure/hls.dart`, HLS fixtures, safe-logging canaries | Verified fixture boundary |
| Credential handling | Credentials and sessions use provider-scoped secure-storage keys; passwords, tokens, MAC addresses, and signed URLs are redacted by the central logger. | `lib/infrastructure/secure_storage.dart`, `lib/core/safe_logging.dart`, secure-storage tests | Verified injected adapter/canary boundary |
| Persistence | Drift tables keep credentials out of the database schema; transactions and rollback are tested. | `lib/infrastructure/drift_database.dart`, Drift tests | Verified in-memory SQLite boundary |
| Dependency review | Locked dependencies are committed and CI exports dependency metadata; pull requests run dependency review. | `pubspec.lock`, `.github/workflows/flutter-ci.yml`, `.github/workflows/security.yml` | Workflow configured |
| Secret scanning | Full-history Gitleaks jobs run in CI and security workflows. | `.github/workflows/flutter-ci.yml`, `.github/workflows/security.yml`, `docs/evidence/github-actions/78f0d1a.md` | Hosted pass verified |
| CodeQL | CodeQL analyzes the repository’s GitHub Actions workflow files. Dart-specific semantic coverage and generated native/C++ autobuild coverage are not claimed because the inspected hosted run found no supported/autobuildable source surface. | `.github/workflows/security.yml`, `docs/evidence/github-actions/78f0d1a.md` | Hosted workflow pass verified |

## Unresolved gates

The provider URL boundary is not a complete SSRF defense for every future adapter. Before adding remote artwork, arbitrary redirects, proxying, or user-controlled local-network access, the application must add explicit redirect policy, private-address policy, DNS-rebinding considerations, response-size limits, timeout limits, and per-adapter allowlists. No production portal credentials or unauthorized services were used for validation.

Deep links, custom URL schemes, exported Android activities, iOS universal links, and desktop protocol handlers are not yet implemented. They therefore remain outside the verified attack surface and must receive a platform-specific review before activation. Web secure storage is subject to browser-origin and HTTPS constraints; the current adapter compiles, but Web runtime persistence and key-storage behavior require a browser test.

The security workflows were executed, failures were classified and fixed, and the corrected run was inspected. On fb756c9, Gitleaks passed while CodeQL failed because the workflow requested absent JavaScript/TypeScript and unautobuildable C/C++ surfaces. On 78f0d1a, CodeQL workflow analysis and Gitleaks passed. This verifies the configured workflow scope; application SSRF, deep-link, platform secure-storage, browser, and runtime security gates remain open. Run records are under `docs/evidence/github-actions/`.

## Required next actions

1. Run the CI and security workflows on `main` and inspect the hosted logs and uploaded dependency evidence.
2. Add integration tests for timeout, redirect, response-size, malformed-file, and private-network handling at each new network boundary.
3. Validate secure-storage behavior on Android, iOS, Windows, macOS, Linux, and HTTPS Web with synthetic canaries.
4. Review native packaging, signing, entitlements, permissions, exported components, and platform sandbox configuration before distribution.

## References

[1]: https://docs.github.com/en/code-security/code-scanning/introduction-to-code-scanning "GitHub code scanning documentation"
[2]: https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependency-review "GitHub dependency review documentation"
[3]: https://github.com/gitleaks/gitleaks-action "Gitleaks GitHub Action"
[4]: https://docs.flutter.dev/data-and-backend/state-mgmt "Flutter application architecture and state-management guidance"
