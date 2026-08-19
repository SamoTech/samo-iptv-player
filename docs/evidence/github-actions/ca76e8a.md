# GitHub Actions Evidence — `ca76e8a`

## Commit

| Field | Value |
|---|---|
| Commit | `ca76e8aaa2c34eb63ba6347f7fc2523aa6c6721b` |
| Subject | `docs(ci): record Linux retry repair verification` |
| Branch | `main` |
| Hosted result | **FAILED — Linux APT index refresh timeout** |

## Required workflow results

| Workflow | Run | Conclusion | Result |
|---|---:|---|---|
| Flutter CI | `32225189093` | in progress at first inspection; required verification continued | Documentation/evidence checks did not identify an application failure |
| Security | `32225189092` | success | CodeQL and full-history secret scan passed; dependency review skipped by existing conditional |
| Flutter Build Matrix | `32225189102` | failure | Android/Web, Windows, macOS, and iOS passed; Linux failed; artifact validation skipped |

## Failure details

The Linux `Install Linux desktop dependencies` step started at `2026-08-19T06:51:31Z` and failed at `2026-08-19T07:01:39Z` with exit code `124`. The newly added 10-minute bounded `apt-get update` command timed out before the install retry loop began. The final diagnostics showed package candidates available from the hosted Ubuntu mirror, but the index refresh did not complete within its single attempt. The exact failed run is preserved at [Flutter Build Matrix run 32225189102](https://github.com/SamoTech/samo-iptv-player/actions/runs/32225189102).

This is classified as the same hosted runner/package-mirror reliability class as 977ebbd, with the failure now isolated to the APT index-refresh stage. The earlier repair was insufficient because it retried installation but not index refresh.

## Corrective action

The workflow now retains the supported `ubuntu-latest` target, bounded network timeouts, diagnostics, noninteractive mode, and package verification, while adding a second bounded APT-index refresh attempt and increasing the step bound to 55 minutes to cover the worst-case bounded update/install sequence. The existing install retry and `dpkg --configure -a` recovery remain in place. Local workflow-structure, shell-syntax, JSON, and diff validation is required before the next push.
