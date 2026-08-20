# Wave 8 Performance Evidence

Wave 8 performance measurements are permitted only after functional target playback exists and must use Flutter profile mode or an equivalent approved release-profile runtime. Required measurements include startup, provider connection, authentication, catalogue load, first frame, buffering, recovery, channel zap, CPU, memory, GPU, network throughput, audio startup, and sustained playback.

The local environment now has Flutter 3.47.0 and a successful Linux/Android build route, but no Android device/emulator runtime, no authorized IPTV source, no physical audio sink, and no real application playback session. Profile-mode IPTV measurements were therefore not run. Build completion, package size, or synthetic fixture timing is not substituted for target playback performance.

| Metric group | Wave 8 result |
|---|---|
| Startup/connection/authentication/catalogue | `BLOCKED_EXTERNAL` |
| First decoded frame | Existing Linux synthetic baseline only; not Wave 8 real-target evidence |
| Buffer/recovery/zap | `BLOCKED_EXTERNAL` |
| CPU/memory/GPU/network | `BLOCKED_EXTERNAL` |
| Audio startup/sustained audio | Virtual-sink probe only; physical/real IPTV output `BLOCKED_EXTERNAL` |
| Profile-mode run | `BLOCKED_EXTERNAL` |

No performance optimization or media backend replacement is justified without measurements from a functional target.
