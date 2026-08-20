# Wave 7 Local Quality Evidence

**Date:** 2026-08-20

## Commands and results

| Check | Result |
|---|---|
| `dart format lib test tool` | PASS |
| `flutter analyze` | PASS; no issues found |
| `flutter test` | PASS; 135 tests |
| `flutter build web --release` | PASS; `build/web` generated |
| `flutter build linux --release` | PASS; Linux release bundle generated |
| `bash -n scripts/*.sh` | PASS |
| `python3 scripts/validate_repository_automation.py` | PASS |
| `bash scripts/validate_artifacts.sh build/wave7-runtime/final-gate/artifacts` | PASS |
| `jq empty` on migration/AI-team/manifest/runtime JSON | PASS |
| UI URL-prefix protocol scan | PASS; no UI protocol logic found |
| Production-layer suspicious URL scan | PASS; no localhost/example runtime URL found |
| `git diff --check` | PASS |

The complete test output ends with `+135: All tests passed!`. The Web and Linux outputs end with `Built build/web` and `Built build/linux/x64/release/bundle/samo_iptv_player`.

These results verify repository quality and build integrity only. They do not prove Android installation, real application UI, real provider, decoded video/audio on a legitimate target, observable audio, recovery, subtitles, persistence, performance, or release acceptance.

Raw gate logs are under `build/wave7-runtime/final-gate/` and are generated evidence; the committed interpretation is this document.
