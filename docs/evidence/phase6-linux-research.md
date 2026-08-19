# Phase 6 Linux Workflow Research

## Sources consulted

1. [GitHub Actions workflow syntax](https://docs.github.com/actions/using-workflows/workflow-syntax-for-github-actions) — GitHub documents `steps[*].timeout-minutes` as the maximum time a step may run before it is killed, with a maximum of 360 minutes.
2. [GitHub Actions limits](https://docs.github.com/en/actions/reference/limits) — GitHub documents a six-hour maximum execution time for a job, confirming that a shorter step bound is needed to fail a stalled dependency step clearly.
3. [Ubuntu package management](https://ubuntu.com/server/docs/how-to/software/package-management/) — Ubuntu recommends APT for Debian packages, recommends `apt-get` rather than interactive `apt` in scripts, documents `/etc/apt/sources.list.d` and `ubuntu.sources`, and identifies package-manager logs as diagnostic evidence.
4. [Ubuntu Noble apt-get manual](https://manpages.ubuntu.com/manpages/noble/en/man8/apt-get.8.html) — the official Noble manual documents `apt-get update` before installation, `--no-install-recommends`, `--assume-yes`, quiet/log-friendly operation, and the package-manager configuration model.

## Applied conclusions

The Linux step should remain on the GitHub-hosted Ubuntu runner and should not remove Linux from the required matrix. The repair uses GitHub’s supported step timeout, `apt-get` rather than interactive `apt`, `DEBIAN_FRONTEND=noninteractive`, explicit `--no-install-recommends`, bounded APT network and lock settings, retry behavior for transient repository failures, diagnostics for runner/sources/package state, and `dpkg-query` verification after installation.

The first hardened attempt at `059acb6` failed after apt installation succeeded because the verification format string used a literal escaped newline. The repair changes `dpkg-query -W -f='${Status}\\n'` to `dpkg-query -W -f='${Status}\n'`. This root cause was confirmed from the downloaded hosted job log and reproduced locally against the installed `bash` package.

16. [GitHub-hosted runners reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) — GitHub documents that `ubuntu-latest` standard public Linux runners are provisioned as fresh environments, that Linux runners have passwordless `sudo`, and that the `ubuntu-slim` single-CPU container has a 15-minute job limit and is unsuitable for heavyweight CI/CD. The current Linux job uses the standard `ubuntu-latest` label, but its dependency step also has an explicit 15-minute bound.
17. [GitHub runner-images apt installation issue #6486](https://github.com/actions/runner-images/issues/6486) — the official runner-images issue records that hosted Ubuntu package indexes may need `sudo apt-get update`, and that intermittent upstream apt slowness, timeouts, or 404s can still occur after refreshing indexes.

## 977ebbd hosted failure

The final evidence push `977ebbd` passed Flutter CI (`32223648243`) and Security (`32223648249`), and Android/Web, Windows, macOS, and iOS Build Matrix jobs passed. The Linux dependency step in Build Matrix `32223648247` failed with exit code 124 at `2026-08-19T06:38:02Z`; the step-level `timeout-minutes: 15` terminated the job while apt diagnostics were still being printed. Dependent artifact validation was skipped. This is classified as a hosted runner/network package-install timeout, not an application or documentation failure.

The repair must retain the Linux target, keep bounded APT command timeouts and diagnostics, and avoid allowing a slow package mirror to consume the entire matrix job without a controlled retry path. The workflow will use the existing supported `ubuntu-latest` runner and explicit APT behavior, with a bounded per-attempt installation/retry strategy recorded in the workflow itself.

## ca76e8a follow-up

The 2ccb1f2 repair successfully added an install retry, but ca76e8a demonstrated that the hosted mirror can stall during `apt-get update` itself. The Linux step began at `06:51:31Z`, the single bounded update attempt timed out at `07:01:39Z` with exit code 124, and the install retry loop was never reached. The next repair therefore retries both the APT index refresh and package installation, with a 55-minute step envelope covering the deliberately bounded worst case while preserving explicit failure rather than accepting partial dependencies.

## 9733dcc follow-up

The two APT-index retry attempts in 9733dcc did not produce a normal command failure; the Linux dependency step was cancelled after approximately twenty minutes, matching the two ten-minute attempts. The commands used `timeout --foreground`, which keeps the child command in the calling process group. The corrective design therefore changes both APT commands to GNU `timeout --kill-after=30s` without `--foreground`, so a timed-out APT process is terminated with a grace period and then forcibly killed before the retry or explicit failure path continues. The supporting GNU timeout semantics were researched from the [GNU Coreutils timeout invocation reference](https://www-zeuthen.desy.de/unix/unixguide/infohtml/coreutils/timeout-invocation.html) and the [Coreutils source](https://github.com/coreutils/coreutils/blob/master/src/timeout.c).
