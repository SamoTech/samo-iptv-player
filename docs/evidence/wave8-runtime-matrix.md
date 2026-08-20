# Wave 8 Runtime Matrix

The matrix uses only `BUILD_VERIFIED`, `RUNTIME_VERIFIED`, `PARTIAL`, `NOT_VERIFIED`, `BLOCKED_EXTERNAL`, and `UNSUPPORTED`. Build evidence is never promoted to runtime evidence.

| Target/route | Provider/UI | Protocol/container | Backend/codec | Video frame | Audio | Recovery | Controls/disposal | Result |
|---|---|---|---|---|---|---|---|---|
| Android SDK/API 37 local build | No provider/UI | APK build only | Android dependency resolution | None | None | None | None | `BUILD_VERIFIED`; not runtime |
| Android AVD `wave8_api36` | No provider/UI | No app launch | Emulator software path | None | None | None | None | `BLOCKED_EXTERNAL`; `/dev/kvm` absent and no ADB device |
| Linux synthetic Xtream baseline | Synthetic server; isolated Wave 5 probe | MPEG-TS | media_kit/libmpv; H.264/AAC | 40 decoded frames at 320×180 | Parameters initialized; physical sink unavailable | Buffering only; complete recovery not verified | Controls and disposal recorded | `PARTIAL`; regression baseline only |
| Linux media_kit virtual-audio probe | Local package audio asset; not IPTV | MP3/audio file | media_kit/libmpv | Not applicable | `RUNTIME_VERIFIED` for virtual-sink PCM: 680,820 bytes, 80.2% non-zero | Not applicable | Open/play/dispose passed | `PARTIAL`; physical audio not proved |
| Linux real IPTV/UI | No authorized provider | Not run | Existing backend retained | Not run | `BLOCKED_EXTERNAL` | `BLOCKED_EXTERNAL` | Not run | `BLOCKED_EXTERNAL` |
| Native HLS | No target/provider | Not run in Wave 8 | Web HLS is separate evidence | Not run | Not run | Not run | Not run | `BLOCKED_EXTERNAL` |
| Direct real MPEG-TS | No target/provider | Not run in Wave 8 | Existing native baseline only | Not run | Not run | Not run | Not run | `BLOCKED_EXTERNAL` |
| Subtitles | No target/provider | SRT/WebVTT/ASS/SSA/embedded not rendered | No implementation change justified | None | Not applicable | Not applicable | Not run | `NOT_VERIFIED` |
| Windows/macOS/iOS/other native | No target/provider | Not run independently | No cross-platform inference | None | None | None | None | `BLOCKED_EXTERNAL` |
| Web | Prior Wave 5/6 evidence only | Web HLS baseline | hls.js/Web backend | Prior evidence | Separate Web evidence | Not Wave 8 proof | Separate evidence | Historical evidence preserved |

## Acceptance conclusion

Wave 8 has enabled the local Android build route and verified a media_kit virtual-audio output route, but the first real IPTV acceptance boundary remains open. Completion still requires a legitimate target, authorized provider/source, real application UI path, decoded video, and observable physical or explicitly approved real-target audio.
