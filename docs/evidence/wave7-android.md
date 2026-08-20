# Wave 7 Android Evidence

## Required path

Wave 7 requires the actual SamoTech IPTV Player installed on Android, launched as the real application, and exercised through the real UI. An isolated media probe, APK build, APK installation, or package documentation is insufficient.

## Current result

| Requirement | Result | Evidence |
|---|---|---|
| Android SDK | `BLOCKED_EXTERNAL` | Flutter doctor: `Unable to locate Android SDK` |
| ADB | `BLOCKED_EXTERNAL` | `adb` command unavailable |
| Emulator/AVD | `BLOCKED_EXTERNAL` | `flutter emulators`: no emulator sources; `emulator`, `sdkmanager`, `avdmanager` unavailable |
| Physical Android device | `BLOCKED_EXTERNAL` | `flutter devices -v` lists only Linux desktop |
| Firebase Test Lab | `BLOCKED_EXTERNAL` | No gcloud/Firebase CLI, project, authentication, APK test matrix, or authorization |
| Actual application UI | `BLOCKED_EXTERNAL` | No legitimate Android runtime |
| Real Live/VOD/Series path | `BLOCKED_EXTERNAL` | No target and no authorized provider |

## Non-claims

The existing hosted Android build jobs are build validation only. They do not prove APK installation, Android media_kit/libmpv runtime, Android HLS, decoded video, observable audio, controls, recovery, or disposal. Web HLS and Linux synthetic evidence are not Android evidence.

## Required next action

Provide a legitimate Android physical device, emulator, or authorized Firebase Test Lab configuration. Then install and launch the actual application, use the real UI, and record the complete authorized provider-to-playback chain.
