# Wave 8 Local Quality Evidence

**Date:** 2026-08-20

## Verification results

| Check | Result | Evidence |
|---|---|---|
| Dart formatter | PASS | `/home/ubuntu/flutter/bin/dart format lib test tool`; 88 files formatted, one new diagnostic tool changed. |
| Flutter analyzer | PASS | `/home/ubuntu/flutter/bin/flutter analyze`; no issues found. |
| Flutter tests | PASS | `/home/ubuntu/flutter/bin/flutter test`; **135 tests passed**. |
| Web release | PASS | `flutter build web --release`; `flutter_bootstrap.js` 13,093 bytes and `main.dart.js` 3,078,713 bytes. |
| Linux release | PASS | DESTDIR-staged `flutter build linux --release`; executable 24,192 bytes. |
| Android release build | PASS | Reversible low-memory Gradle build; `app-release.apk` 102,741,325 bytes. |
| Repository automation | PASS | `scripts/validate_repository_automation.py`; five workflow files valid. |
| Workflow YAML | PASS | Saved PyYAML validator; five workflow files valid. |
| Artifact manifest | PASS | `scripts/validate_artifacts.sh build/wave8-artifacts`; six non-empty artifacts and SHA256/release manifest written. |
| JSON | PASS | `MIGRATION_STATUS.json`, `AI_TEAM_STATUS.json`, and `docs/evidence/EVIDENCE_MANIFEST.json` parse successfully. |
| Security boundary | PASS with intentional fixture matches | Production source has no UI protocol-prefix logic, prohibited proxy/relay identifiers, credential URLs, or placeholder URLs. Test-only credential-shaped and `unresolved.invalid` fixtures remain intentional redaction/rejection cases. |
| Diff integrity | PASS | `git diff --check`. |

## Build caveat

The first Android build exposed a missing API 37 platform and missing `javac`, then a Gradle daemon memory boundary caused by the repository’s 8 GiB JVM setting on a 3.8 GiB host. API 37/Build-Tools 37.0.0 and OpenJDK 21 JDK headless were installed. A reversible one-worker/1.5 GiB Gradle override produced the APK and restored `android/gradle.properties` byte-for-byte. This is a local build result only.

## Acceptance boundary

The local gate is green, but it does not prove Android runtime, actual application UI, authorized IPTV, decoded real video, physical/real-target audio, complete recovery, subtitle rendering, or profile-mode performance. Those remain classified in the Wave 8 evidence matrix and final audit.
