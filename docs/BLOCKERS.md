# Blockers

## FLUTTER_SDK_UNAVAILABLE — RESOLVED LOCALLY

**Original blocker:** The initial environment check returned `flutter: command not found` and `dart: command not found` on **2026-08-19**.

**Resolution evidence:** The stable Flutter repository was installed at `/home/ubuntu/flutter`; version verification returned **Flutter 3.47.0** and **Dart 3.13.0**. The six-target project was then generated successfully.

**Remaining limitation:** The SDK binaries are not on the default PATH, so commands in this environment use absolute paths. `flutter doctor -v` also reports missing Android SDK, Chrome, and Linux desktop build dependencies. Those are runner/toolchain prerequisites for target-specific builds, not blockers for Dart unit verification.

**Automated continuation:** CI must install the same pinned Flutter channel/version and cache key, then run formatting, analysis, tests, and target builds on the correct hosted runners. Android, Apple, Windows, and store/distribution credentials remain external release prerequisites and must be detected explicitly.

This resolved blocker never justified deleting the original Python implementation or claiming platform support before verification.
