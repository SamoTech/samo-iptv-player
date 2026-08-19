# GitHub Actions Evidence — cbb2f32

**Commit:** `cbb2f32` (`feat(ui): add responsive IPTV shell foundation`)  
**Repository:** `SamoTech/samo-iptv-player`  
**Recorded during Phase 4 continuation:** 2026-08-19

| Workflow run | Result | Jobs/evidence |
|---:|---|---|
| `32200812302` | PASS | Flutter CI completed successfully, including formatting, analyzer, tests, Drift generated-code check, dependency metadata, and secret scan |
| `32200812276` | FAIL | Security CodeQL jobs failed because the workflow requested JavaScript/TypeScript and C/C++ analysis for source surfaces not present or not autobuildable; Gitleaks passed and dependency review was skipped on push |
| `32200812318` | Completed result recorded by GitHub | Build Matrix result was inspected; the later fb756c9 run provides the complete per-target failure evidence used for the fix |

The cbb2f32 workflow files were therefore not treated as verified solely because they existed or because local checks passed. The Security failure was classified as a **workflow configuration/source-scope failure**, not ignored or disabled. The required follow-up was to scope CodeQL to the repository’s actual GitHub Actions workflow language and rerun the workflow after a pushed fix.

No native release claim was made from this run. The original Python/PySide6 implementation remains protected as the behavioral reference.
