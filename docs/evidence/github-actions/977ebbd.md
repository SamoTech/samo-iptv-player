# GitHub Actions Evidence — `977ebbd`

## Commit

| Field | Value |
|---|---|
| Commit | `977ebbd084b0125ce667debd7806f80e37755b43` |
| Subject | `docs(ci): record 410aee5 hosted verification` |
| Branch | `main` |
| Hosted result | **FAILED — Linux hosted dependency timeout** |

## Required workflow results

| Workflow | Run | Conclusion | Result |
|---|---:|---|---|
| Flutter CI | `32223648243` | success | All jobs passed |
| Security | `32223648249` | success | CodeQL and full-history secret scan passed; dependency review skipped by existing conditional |
| Flutter Build Matrix | `32223648247` | failure | Windows, macOS, iOS, and Android/Web passed; Linux failed; artifact validation skipped because it depended on Linux |

## Failure details

The Linux `Install Linux desktop dependencies` step failed at `2026-08-19T06:38:02Z` with process exit code `124`. The step had reached its explicit `timeout-minutes: 15` bound while apt diagnostics were being emitted. This is classified as a hosted runner/package-mirror timeout, not an application, documentation, security, or artifact-content failure.

The failure log showed package candidates available from the hosted Ubuntu mirror and no package-verification failure. Because the Linux matrix job failed, `Validate hosted artifacts and checksums` was skipped. The exact failed run is preserved at [Flutter Build Matrix run 32223648247](https://github.com/SamoTech/samo-iptv-player/actions/runs/32223648247).

## Corrective action

The workflow repair retains the supported `ubuntu-latest` Linux target and the existing bounded APT options, diagnostics, noninteractive mode, and post-install `dpkg-query` verification. It changes the dependency step bound to 35 minutes, allows the index refresh up to 10 minutes, and performs up to two 12-minute bounded install attempts with `dpkg --configure -a` recovery between attempts. This addresses transient hosted mirror slowness without silently accepting an incomplete installation. The official-source rationale and URLs are recorded in `docs/evidence/phase6-linux-research.md`.

A local automation/YAML-structure, shell-syntax, JSON, and diff validation passed before the corrective push. The corrective commit and its hosted re-verification remain required.
