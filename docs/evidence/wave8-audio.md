# Wave 8 Audio Evidence

## Physical audio boundary

The sandbox has no `/dev/snd`, `/proc/asound/cards` is absent, and the original PulseAudio connection was refused. Therefore no physical speaker/headphone output can be observed. Wave 8 does not treat media metadata or `audioInitialized` alone as physical-audio acceptance.

## Approved virtual-sink attempt

PulseAudio 16.1 was already available and a local user-session `module-null-sink` named `wave8_null` was started. The media_kit Linux probe opened the existing package audio asset `Audio.mp3` from the installed `video_player` example assets and played it through the staged Flutter Linux binary. The probe completed with no player errors and disposed the Player.

| Observation | Result |
|---|---|
| `openCompleted` | `true` |
| `playCompleted` | `true` |
| `audioInitialized` | `true` |
| Format | `floatp` |
| Channels | stereo; 2 channels |
| Sample rate | 44,100 Hz |
| Media-player errors | none |
| Disposal | `true` |
| Virtual sink monitor bytes | 680,820 |
| Non-zero monitor bytes | 545,872 |
| Non-zero ratio | 0.801786 |

The non-zero PCM monitor result is evidence that the media_kit process produced audio samples to the named virtual sink. PulseAudio’s official documentation describes `module-null-sink` as silently dropping data, so this is not proof of audible physical output. The result is classified as **virtual-output runtime evidence**, while physical audio remains `BLOCKED_EXTERNAL`.

## Required next action

A future authorized target with a real or approved observable audio sink must repeat the same evidence for the real IPTV stream and record codec, channel count, sample rate, initialization, actual output, volume, mute, and track-selection behavior. No real IPTV provider or target session was available in Wave 8.
