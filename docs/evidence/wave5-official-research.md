# Wave 5 Official Runtime Research

**Scope:** Android-first runtime acquisition, Flutter integration testing, GitHub-hosted runner boundaries, Firebase Test Lab, and performance measurement.

## Flutter integration testing

Flutter’s official integration-test guide states that integration tests can run on physical devices or emulators and describes separate paths for desktop, mobile, browser, and Firebase Test Lab execution [1]. The Android-device example connects a device and runs `flutter test integration_test/app_test.dart`; this is the relevant acceptance shape for Wave 5 because it installs and exercises the application rather than only compiling an APK.

The same guide identifies Firebase Test Lab as a supported route for automated device testing. Firebase’s official Flutter guide states that Flutter integration tests can be packaged for Android and iOS Test Lab execution and that results are analyzed through platform-specific Test Lab result documentation [2]. This is a legitimate future external path, but no Firebase project/device run was performed in this sandbox and no hosted runtime claim is made.

## Android Emulator

Android’s official emulator documentation describes the emulator as a virtual Android device for testing across device configurations and API levels. Its required sequence is to verify system requirements, create an Android Virtual Device, run the application on the emulator, and then exercise the application as on a device [3]. The current environment has no Android SDK, ADB, AVD, or emulator source, so Wave 5 Android runtime acceptance is `BLOCKED_EXTERNAL` rather than a code problem.

## GitHub-hosted runners

GitHub’s official hosted-runner reference describes standard public-repository jobs as new virtual machines and documents that Linux runners support Android SDK hardware acceleration [4]. It also distinguishes runner hardware from device runtime and documents virtualization limitations, including nested-virtualization limits on arm64 macOS runners [4]. The repository’s Build Matrix creates platform artifacts but does not provision an Android emulator, install the application, run Flutter integration tests, or capture decoded frames/audio. Therefore its success remains build/artifact evidence, not Wave 5 runtime evidence.

## Performance measurement

Flutter’s official performance documentation states that performance analysis should be performed in profile mode rather than debug mode. It describes a 60-fps target, approximately 16 ms per frame, UI/GPU frame graphs, jank, and the need to review the UI and raster/GPU threads [5]. Wave 5 performance evidence must therefore be recorded from a profile-capable target and kept separate from release compilation, synthetic fixture timing, or hosted artifact results.

## Current decision

No Android runtime code change or second media backend is justified by the current environment. The next legitimate step is to acquire an Android emulator, authorized physical device, or approved Test Lab path, then run the existing application architecture against the synthetic MP4/HLS/MPEG-TS fixtures and an authorized/synthetic Xtream server. The Wave 4 Linux video evidence is not promoted to Android, and Web HLS is not used as proof of Android HLS.

## References

[1]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test documentation"
[2]: https://firebase.google.com/docs/test-lab/flutter/integration-testing-with-flutter "Firebase official Flutter integration-testing documentation"
[3]: https://developer.android.com/studio/run/emulator "Android Developers official emulator documentation"
[4]: https://docs.github.com/en/actions/reference/runners/github-hosted-runners "GitHub official hosted runners reference"
[5]: https://docs.flutter.dev/perf/ui-performance "Flutter official performance profiling documentation"
