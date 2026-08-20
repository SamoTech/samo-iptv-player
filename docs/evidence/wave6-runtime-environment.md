# Wave 6 Target Runtime Environment

**Inspection date:** 2026-08-20

## Official guidance used

Flutter’s official Android setup guidance requires an Android SDK/toolchain and a connected physical device or emulator for Android development and testing [1]. Flutter’s integration-test guidance distinguishes runtime execution on physical devices/emulators from compilation [2]. Firebase Test Lab is a legitimate hosted alternative for Android virtual or physical devices, but its command-line path requires a configured Google/Firebase project and authenticated `gcloud` environment [3] [4]. GitHub-hosted build runners are virtual workflow machines and are not treated as an attached device runtime [5].

## Discovery results

| Capability | Result | Evidence |
|---|---|---|
| Flutter | Available: stable 3.47.0; Dart 3.13.0; Ubuntu 24.04.4 | `flutter doctor -v` |
| Android SDK | **Unavailable** | Flutter reports `Unable to locate Android SDK`; `adb`, `emulator`, `sdkmanager`, and `avdmanager` are absent |
| Android emulator/AVD | **Unavailable** | `flutter devices -v` lists only Linux; no emulator tools or AVD were found |
| Physical USB device | **Unavailable** | `flutter devices -v` lists only Linux desktop |
| Linux target | Available | Flutter reports clang 18.1.3, CMake 3.28.3, Ninja 1.11.1, OpenGL llvmpipe, Linux desktop device |
| Audio output | **Unavailable** | `/dev/snd` absent; `pactl info` reports connection refused; `pw-cli`, `aplay`, and `arecord` absent |
| Chrome browser | Unavailable locally | Flutter reports Chrome executable not found; Chromium is present but is not the configured Chrome executable for Flutter doctor |
| Firebase Test Lab CLI | Unavailable locally | `gcloud` and `firebase` commands absent; no hosted test was launched |
| GitHub self-hosted runners | None | GitHub API reports `total_count: 0`, `runners: []` |
| GitHub-hosted workflows | Available for build/validation only | Existing Flutter CI, Security, Build Matrix, Release, and Vercel workflows are active; prior Wave 5 runs were successful build/security/source-validation evidence |
| macOS runtime | Unavailable | No attached macOS runner/device in the current environment |
| Windows runtime | Unavailable | No attached Windows runner/device in the current environment |
| iOS runtime | Unavailable | No attached iOS device/macOS runner in the current environment |

The raw command output is preserved in `build/wave6-runtime/environment-discovery.txt`; hosted-alternative discovery is preserved in `build/wave6-runtime/hosted-runtime-alternatives.txt`.

## Wave 6 classification

Android is **`BLOCKED_EXTERNAL`** because there is no SDK, ADB, emulator, AVD, or physical device. The Linux target is available, but it is not an acceptance target for Wave 6 until an observable audio output path exists. Firebase Test Lab is a legitimate future route, but the current sandbox lacks `gcloud`, Firebase credentials/project configuration, and a prepared integration-test invocation. No external hosted runtime or paid test job was started without the necessary authorization and configuration.

The Wave 5 Linux synthetic Xtream/native MPEG-TS result remains a regression baseline. It will not be repeated as the main objective or promoted to Wave 6 real-target acceptance.

## References

[1]: https://docs.flutter.dev/platform-integration/android/setup "Flutter official Android setup"
[2]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test guidance"
[3]: https://firebase.google.com/docs/test-lab/android/get-started "Firebase Test Lab official Android getting started"
[4]: https://firebase.google.com/docs/test-lab/android/command-line "Firebase Test Lab official gcloud command-line guidance"
[5]: https://docs.github.com/actions/using-github-hosted-runners/about-github-hosted-runners "GitHub official hosted runner guidance"
