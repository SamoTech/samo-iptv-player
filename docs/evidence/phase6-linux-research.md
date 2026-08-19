# Phase 6 Linux Workflow Research

## Sources consulted

1. [GitHub Actions workflow syntax](https://docs.github.com/actions/using-workflows/workflow-syntax-for-github-actions) — GitHub documents `steps[*].timeout-minutes` as the maximum time a step may run before it is killed, with a maximum of 360 minutes.
2. [GitHub Actions limits](https://docs.github.com/en/actions/reference/limits) — GitHub documents a six-hour maximum execution time for a job, confirming that a shorter step bound is needed to fail a stalled dependency step clearly.
3. [Ubuntu package management](https://ubuntu.com/server/docs/how-to/software/package-management/) — Ubuntu recommends APT for Debian packages, recommends `apt-get` rather than interactive `apt` in scripts, documents `/etc/apt/sources.list.d` and `ubuntu.sources`, and identifies package-manager logs as diagnostic evidence.
4. [Ubuntu Noble apt-get manual](https://manpages.ubuntu.com/manpages/noble/en/man8/apt-get.8.html) — the official Noble manual documents `apt-get update` before installation, `--no-install-recommends`, `--assume-yes`, quiet/log-friendly operation, and the package-manager configuration model.

## Applied conclusions

The Linux step should remain on the GitHub-hosted Ubuntu runner and should not remove Linux from the required matrix. The repair uses GitHub’s supported step timeout, `apt-get` rather than interactive `apt`, `DEBIAN_FRONTEND=noninteractive`, explicit `--no-install-recommends`, bounded APT network and lock settings, retry behavior for transient repository failures, diagnostics for runner/sources/package state, and `dpkg-query` verification after installation.

The first hardened attempt at `059acb6` failed after apt installation succeeded because the verification format string used a literal escaped newline. The repair changes `dpkg-query -W -f='${Status}\\n'` to `dpkg-query -W -f='${Status}\n'`. This root cause was confirmed from the downloaded hosted job log and reproduced locally against the installed `bash` package.
