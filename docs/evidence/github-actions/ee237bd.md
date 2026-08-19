# GitHub Actions Evidence — ee237bd

**Repository:** `SamoTech/samo-iptv-player`  
**Commit:** `ee237bd338f0bd516fc6b109e62d44c2f654a2db`  
**Push:** 2026-08-19 03:30 UTC

## Workflow results

| Workflow | Run ID | Result | Job evidence |
|---|---:|---|---|
| Flutter CI | `32212355212` | Success | Formatting, analyzer, 58 tests, Drift generated-code reproducibility, dependency metadata, and Gitleaks passed. |
| Security | `32212355535` | Success | CodeQL workflow-language analysis and full-history Gitleaks passed. Dependency review was skipped for the push event. |
| Flutter Build Matrix | `32212355178` | Success | Android/Web, Linux, Windows, macOS, unsigned iOS, and dependent artifact validation all passed. |

## Hosted artifact inventory

The GitHub API reported six non-expired artifacts for Build Matrix run `32212355178`. Sizes are compressed artifact sizes in bytes.

| Artifact | Bytes | Expired |
|---|---:|---|
| `validated-artifact-manifest` | 1,172 | false |
| `android-web-release` | 134,169,712 | false |
| `windows-release` | 34,154,528 | false |
| `macos-release` | 37,048,843 | false |
| `ios-unsigned-validation` | 14,965,528 | false |
| `linux-release` | 8,473,838 | false |

## Interpretation

This final retry confirms that the Smart Import commit and its hosted-evidence follow-up both pass the configured CI, security, six-target build, and checksum/manifest gates. The result does **not** prove real-provider authorization, production MAG/Stalker compatibility, runtime playback, Web persistence, end-user device smoke behavior, signing, or full feature parity. The workflows continue to emit non-failing Node.js 20 deprecation annotations for third-party actions.
