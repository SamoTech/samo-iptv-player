# GitHub Actions Evidence — `4bdefef`

## Commit

| Field | Value |
|---|---|
| Commit | `4bdefef2099efb23b86de3a9a4054e5d011f3def` |
| Subject | `fix(ci): kill stalled Linux apt subprocesses` |
| Branch | `main` |
| Hosted result | **GREEN** |

## Required workflows

| Workflow | Run | Conclusion | URL |
|---|---:|---|---|
| Flutter CI | `32227924013` | **success** | [Actions run](https://github.com/SamoTech/samo-iptv-player/actions/runs/32227924013) |
| Security | `32227923876` | **success** | [Actions run](https://github.com/SamoTech/samo-iptv-player/actions/runs/32227923876) |
| Flutter Build Matrix | `32227923951` | **success** | [Actions run](https://github.com/SamoTech/samo-iptv-player/actions/runs/32227923951) |

## Job-level inspection

### Flutter CI — `32227924013`

| Job | Status | Conclusion |
|---|---|---|
| Format, analyze, test, and generated-code check | completed | success |
| Secret scan | completed | success |
| Dependency metadata and package health | completed | success |

### Security — `32227923876`

| Job | Status | Conclusion |
|---|---|---|
| Full-history secret scan | completed | success |
| CodeQL GitHub Actions workflow analysis | completed | success |
| Dependency review | completed | skipped |

Dependency review was skipped by the existing conditional because the push did not provide a dependency-changing pull-request context. CodeQL and full-history secret scanning passed.

### Flutter Build Matrix — `32227923951`

| Job | Status | Conclusion |
|---|---|---|
| Linux release build | completed | success |
| Android and Web release builds | completed | success |
| macOS release build | completed | success |
| iOS unsigned validation build | completed | success |
| Windows release build | completed | success |
| Validate hosted artifacts and checksums | completed | success |

The Linux job completed after the APT retry and GNU timeout process-group repair. The dependent artifact validator consumed all platform artifacts and passed. This establishes hosted build/CI/security/artifact verification, not runtime, device, signing, release, or store-publication verification.
