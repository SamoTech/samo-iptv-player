# Wave 7 Official Runtime-Acquisition Research

## Firebase Test Lab

Firebase’s official gcloud CLI guidance requires adding Firebase to the Android project, installing/updating the Google Cloud SDK, authenticating with `gcloud auth login`, configuring the Firebase project with `gcloud config set project PROJECT_ID`, querying available models/versions/locales, running the Android test, and retrieving/analyzing results through the Firebase console [1]. Wave 7 therefore requires a Google Cloud/Firebase project, authenticated account, `gcloud`, a built APK, an instrumentation/integration test, a supported device model/test matrix, and result retrieval. The current environment has none of the CLI/project/authentication prerequisites; no paid external test was started.

## Self-hosted GitHub runner

GitHub’s official documentation defines a self-hosted runner as a physical, virtual, containerized, on-premises, or cloud system that the repository owner deploys and manages to execute Actions jobs [2]. The owner is responsible for the machine’s operating system and software, and the repository currently has zero registered self-hosted runners. A hosted build runner is therefore not treated as an attached device runtime.

## Flutter Android target

Flutter’s official Android setup path supports running on a physical Android device or Android Emulator after the Android SDK/toolchain is configured [3]. Flutter’s integration-test guidance distinguishes physical-device/emulator execution and Firebase Test Lab from local compilation [4]. The current `flutter doctor -v` reports no Android SDK, and `flutter devices -v` reports only Linux desktop.

## Wave 7 decision

The legitimate alternatives were investigated in priority order. Android, Firebase Test Lab, self-hosted runner, audio-capable Linux, Windows, macOS, and iOS remain external prerequisites. No unauthorized service, provider, credential, project, or paid hosted test was used.

## References

[1]: https://firebase.google.com/docs/test-lab/android/command-line "Firebase Test Lab official gcloud CLI guidance"
[2]: https://docs.github.com/en/actions/concepts/runners/self-hosted-runners "GitHub official self-hosted runner guidance"
[3]: https://docs.flutter.dev/platform-integration/android/setup "Flutter official Android setup"
[4]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test guidance"
