# Task 44 Official Research Notes

## Sources

1. Flutter `AppLifecycleListener`: https://api.flutter.dev/flutter/widgets/AppLifecycleListener-class.html
2. Flutter UI performance profiling: https://docs.flutter.dev/perf/ui-performance
3. Flutter desktop support: https://docs.flutter.dev/platform-integration/desktop
4. Flutter iOS deployment: https://docs.flutter.dev/deployment/ios

## Applicable guidance

Flutter’s official `AppLifecycleListener` API provides callbacks for application state transitions such as resume, inactive, hide, show, pause, restart, detach, and exit requests. The lifecycle state machine differs by platform, including transitions that occur only on iOS and Android; therefore this project must record platform-specific lifecycle behavior rather than assume a single universal sequence.

Flutter’s official performance guide states that performance measurements should be made on physical devices in profile mode because debug mode and emulators/simulators are not representative of release behavior. Flutter targets approximately 60 frames per second, with roughly 16 milliseconds available per frame; DevTools Performance View and the performance overlay are the official tools for UI/raster analysis. No physical device or profile-mode measurement is available in the current Linux sandbox, so Task 44 must preserve explicit NOT TESTED statuses where those prerequisites are absent.

Flutter’s official desktop guidance documents native Windows, macOS, and Linux builds and requires the corresponding platform development environment. The current sandbox cannot provide macOS or Windows hosts and lacks the full Linux desktop prerequisite set; hosted/native build results are build evidence, not device runtime smoke evidence.

Flutter’s official iOS deployment guide requires Xcode on macOS for iOS build/release workflows and signing. The current Linux sandbox cannot perform iOS device or release validation; any iOS status must remain scaffolded/build-only unless hosted/device evidence is available.
