# Wave 6 Official Runtime Research

## Flutter integration testing

Flutter’s official integration-test guidance states that `flutter drive` runs tests on a physical device or emulator and separately documents Firebase Test Lab as a hosted-device option [1]. The guidance distinguishes integration runtime execution from unit/widget testing and compilation.

## Android setup

Flutter’s official Android setup documentation describes the Android SDK/toolchain and physical-device or Android Emulator paths required for Android development and testing [2]. The current environment’s `flutter doctor -v` reports that the Android SDK cannot be located, and `flutter devices -v` lists only Linux desktop.

## Firebase Test Lab alternative

Firebase’s official command-line guidance requires the Google Cloud SDK, a configured Firebase project, `gcloud config set project PROJECT_ID`, and `gcloud auth login` before running Android tests [3]. The current environment has neither `gcloud` nor `firebase`, and no authorized Firebase project or account configuration is available. No hosted test was launched.

## Media/audio/subtitle boundary

The official media_kit API documentation exposes audio/subtitle track selection and buffering/player state surfaces [4]. These API surfaces are contract capabilities, not evidence of actual target audio output or rendered subtitles. Wave 6 therefore requires runtime observation on a legitimate target and does not infer audio or subtitles from metadata or package documentation.

## Performance boundary

Flutter’s official integration-test profiling guidance describes collecting runtime performance metrics from integration tests [5]. Wave 6 requires profile-mode measurements and explicitly rejects debug-mode performance claims; no profile-mode target was available in the current environment.

## References

[1]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test guidance"
[2]: https://docs.flutter.dev/platform-integration/android/setup "Flutter official Android setup"
[3]: https://firebase.google.com/docs/test-lab/android/command-line "Firebase Test Lab official gcloud command-line guidance"
[4]: https://pub.dev/documentation/media_kit/latest/ "Official media_kit API documentation"
[5]: https://docs.flutter.dev/cookbook/testing/integration/profiling "Flutter official integration-test profiling guidance"
