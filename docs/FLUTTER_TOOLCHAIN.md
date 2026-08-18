# Flutter Toolchain Evidence

## Selected versions

| Tool | Version | Source/evidence |
|---|---|---|
| Flutter | 3.47.0 stable | `/home/ubuntu/flutter/bin/flutter --version` |
| Dart | 3.13.0 stable | `/home/ubuntu/flutter/bin/dart --version` |
| Flutter framework revision | `4cf2416426` | Flutter version output |
| Flutter engine revision | `5f77625673` | Flutter version output |

The generated project contains target directories for **Android, iOS, Windows, macOS, Linux, and Web**. `flutter create --platforms=android,ios,windows,macos,linux,web --org com.samotech --project-name samo_iptv_player --no-pub .` completed successfully in the new repository.

## Local environment limitations

`flutter doctor -v` reports that the current Linux sandbox does not have the Android SDK, Chrome, or the Linux desktop build dependencies (`clang++`, CMake, Ninja, GTK development libraries). The local environment is therefore suitable for Dart formatting, analysis, unit/widget tests, and source inspection after dependency resolution, but it is not evidence for Android, Web-browser, or Linux desktop release builds.

Native platform build evidence must be produced on the appropriate GitHub-hosted runners. The CI workflow must install Flutter 3.47.0 explicitly or use a repository-controlled version policy that is updated deliberately with verification.
