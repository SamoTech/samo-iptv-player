# Wave 8 Official Runtime-Enablement Research

**Research date:** 2026-08-20

## Android SDK command-line tools

Android’s official `sdkmanager` documentation states that `sdkmanager` is supplied by the Android SDK Command-Line Tools package. The documented headless path is to download the command-line tools package, place its contents under `android_sdk/cmdline-tools/latest`, then use `sdkmanager --list`, `sdkmanager "platform-tools" "platforms;android-36"`, and `sdkmanager --licenses` as appropriate [1]. Android documents package paths, stable-channel selection, and license acceptance as part of the installation flow.

## Flutter Android setup

Flutter’s official Android setup documentation states that Android Studio can run Flutter apps on a physical Android device or Android Emulator. It documents Android SDK Platform API 36, Android SDK Build-Tools, Command-line Tools, Emulator, Platform-Tools, CMake, and NDK side-by-side, followed by `flutter doctor --android-licenses` and setup validation [2]. The local attempt must therefore use official SDK tooling and verify `flutter doctor`, ADB, sdkmanager, avdmanager, emulators, and devices.

## Wave 8 decision

The repository will attempt local installation only if it can proceed without credentials, paid services, privileged infrastructure, destructive system changes, or user authorization. It will not create Firebase/Google Cloud projects or billing, register self-hosted infrastructure, or invent an audio sink that hides failure. If local enablement fails, the exact technical boundary and user prerequisite will be recorded once.

## References

[1]: https://developer.android.com/tools/sdkmanager "Android Developers: sdkmanager"
[2]: https://docs.flutter.dev/platform-integration/android/setup "Flutter: Set up Android development"

## PulseAudio virtual sink

The official PulseAudio module documentation describes `module-null-sink` as a simple null sink whose written data is silently dropped and whose clock is driven by system time [3]. A local null sink can therefore verify that a media client writes PCM to a virtual output route, but it cannot prove audible speaker/headphone output. Wave 8 records virtual-sink bytes separately and will not promote them to physical-audio acceptance.

[3]: https://www.freedesktop.org/wiki/Software/PulseAudio/Documentation/User/Modules/ "PulseAudio official user module documentation"

## Hosted runtime routes

Firebase’s official gcloud CLI guide requires the Google Cloud SDK/gcloud CLI, Google-account authentication with `gcloud auth login`, a selected Firebase project via `gcloud config set project PROJECT_ID`, and a test APK/instrumentation or other supported test input before a device matrix can be run [4]. Wave 8 did not create a project, request billing, authenticate, or launch a paid Test Lab job.

GitHub’s official self-hosted-runner guide requires access to the machine that will host the runner. Adding a repository runner requires repository-owner access, while organization runners require organization-owner or administrator access [5]. The selected repository reports zero registered self-hosted runners, and no runner infrastructure was registered or created.

[4]: https://firebase.google.com/docs/test-lab/android/command-line "Firebase Test Lab: Start testing with the gcloud CLI"
[5]: https://docs.github.com/en/actions/how-tos/manage-runners/self-hosted-runners/add-runners "GitHub Docs: Adding self-hosted runners"
