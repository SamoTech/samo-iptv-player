# GitHub Actions Evidence — `2ccb1f2`

## Commit

| Field | Value |
|---|---|
| Commit | `2ccb1f2f9e436dff99a7cbaf66a3e4d0cc75685b` |
| Subject | `fix(ci): retry slow Linux package installation` |
| Branch | `main` |
| Hosted result | **GREEN** |

## Required workflows

| Workflow | Run | Conclusion | URL |
|---|---:|---|---|
| Flutter CI | `32224442767` | **success** | [Actions run](https://github.com/SamoTech/samo-iptv-player/actions/runs/32224442767) |
| Security | `32224442884` | **success** | [Actions run](https://github.com/SamoTech/samo-iptv-player/actions/runs/32224442884) |
| Flutter Build Matrix | `32224442965` | **success** | [Actions run](https://github.com/SamoTech/samo-iptv-player/actions/runs/32224442965) |

## Job-level inspection

### Flutter CI — `32224442767`

| Job | Status | Conclusion |
|---|---|---|
| Format, analyze, test, and generated-code check | completed | success |
| Dependency metadata and package health | completed | success |
| Secret scan | completed | success |

### Security — `32224442884`

| Job | Status | Conclusion |
|---|---|---|
| Full-history secret scan | completed | success |
| CodeQL GitHub Actions workflow analysis | completed | success |
| Dependency review | completed | skipped |

Dependency review remained skipped by the workflow's existing conditional because this push did not provide a dependency-changing pull-request context. CodeQL and full-history secret scanning passed, and the Security workflow completed successfully.

### Flutter Build Matrix — `32224442965`

| Job | Status | Conclusion |
|---|---|---|
| Android and Web release builds | completed | success |
| Linux release build | completed | success |
| macOS release build | completed | success |
| iOS unsigned validation build | completed | success |
| Windows release build | completed | success |
| Validate hosted artifacts and checksums | completed | success |

## Repair verification

The repaired Linux dependency step completed successfully after the 977ebbd hosted timeout. The workflow retained bounded APT timeouts, retry settings, diagnostics, noninteractive installation, and `dpkg-query` verification while increasing the step bound to 35 minutes and adding one controlled recovery retry. The hosted artifact validator then consumed all five platform outputs and passed.

This evidence establishes hosted **build/CI/security/artifact** verification for the Linux workflow repair. It does not claim runtime, device, signing, release, or store-publication verification.
