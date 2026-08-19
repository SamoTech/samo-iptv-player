# GitHub Actions Evidence — dcb438e

## Scope

This commit migrated `github/codeql-action/init` and `github/codeql-action/analyze` from v3 to v4. Combined with checkout v7, upload-artifact v7, download-artifact v8, and Gitleaks v3, all targeted workflows now use Node.js 24-compatible action majors.

## Required workflow results

| Workflow | Run ID | Result |
|---|---:|---|
| Flutter CI | 32215931187 | SUCCESS; format/analyze/test/generated-code, dependency evidence, and Gitleaks jobs passed |
| Security | 32215931122 | SUCCESS; CodeQL v4 and full-history Gitleaks v3 jobs passed; dependency review skipped because the event was push |
| Flutter Build Matrix | 32215931162 | SUCCESS; Android/Web, Linux, Windows, macOS, unsigned iOS, and hosted artifact validation passed |

## Warning verification

The final hosted log scan searched all three required workflow logs for `Node.js 20`, deprecated Node action notices, `gitleaks-action@v2`, checkout/artifact v4, and CodeQL init/analyze v3 references. **No targeted warning matches were found.**

## Runtime prerequisite

The upgraded Node.js 24 actions require an Actions runner at or above `v2.327.1`. GitHub-hosted runners used by this repository satisfy that prerequisite.
