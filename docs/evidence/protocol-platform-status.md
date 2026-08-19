# Protocol Platform Status Evidence

## Current sandbox

Flutter 3.47.0/Dart 3.13.0 was restored from the official stable archive. `flutter doctor -v` reports the pinned SDK and one connected Linux desktop device. The local Android SDK is missing, Chrome is not discoverable through Flutter’s expected executable name, and the Linux native toolchain is incomplete because clang++, CMake, Ninja, and GTK 3 development libraries are unavailable. No Android, iOS, Windows, or macOS device/runner is connected.

The local Web release build passed and the browser shell booted. The controlled Web HLS fixture also produced application decoded frames through `WebHlsPlaybackEngine` after the media_kit Web gap was demonstrated. Direct Web MPEG-TS remains not verified; these Web results are separate from native runtime evidence.

## Classification

| Target | Build | Runtime/device | Decoded protocol evidence | Release |
|---|---|---|---|---|
| Web | PASS — Web release bundle | PASS — local shell startup, persisted HLS provider hydration | Controlled Web MP4 and controlled Web HLS decoded-frame evidence (`19` frames at `320×180`) verified; direct MPEG-TS not verified; RTSP/RTMP/RTP/UDP/SRT explicitly unsupported | Development/test only |
| Android | Hosted artifact previously verified at final checkpoint | NOT_VERIFIED — no SDK/device in current sandbox | No protocol decoded-frame evidence | Signing/release not verified |
| iOS | Hosted unsigned validation previously verified at final checkpoint | NOT_VERIFIED — requires macOS runner/device | No protocol decoded-frame evidence | Signing/release not verified |
| Windows | Hosted artifact previously verified at final checkpoint | NOT_VERIFIED — no Windows runner/device | No protocol decoded-frame evidence | Signing/release not verified |
| macOS | Hosted artifact previously verified at final checkpoint | NOT_VERIFIED — no macOS runner/device | No protocol decoded-frame evidence | Signing/release not verified |
| Linux | NOT_VERIFIED locally — clang++, CMake, Ninja, and GTK 3 development libraries missing | NOT_VERIFIED — device enumerates but native app was not run | Direct MPEG-TS transport/provider integration evidence only; no native app decoded frame | Release not verified |

## Evidence

Raw diagnostic outputs are preserved in `build/runtime-closure-flutter-doctor-current.txt` and `build/runtime-closure-flutter-devices-current.txt`, with earlier protocol snapshots retained in `build/protocol-flutter-doctor.txt` and `build/protocol-flutter-devices.txt`. The matrix is `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`; application evidence is in `docs/evidence/runtime-playback/`. No platform status is promoted from build success to runtime or release success.
