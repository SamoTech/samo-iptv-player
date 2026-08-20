# Phase 9 Official Research

Phase 9 release engineering decisions were checked against current official documentation before implementation.

| Topic | Decision | Source |
|---|---|---|
| GitHub release creation | Release automation must attach validated binary assets and may generate release notes; tag and release metadata must be explicit. | [GitHub — Managing releases in a repository](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository) |
| Reusable workflows | The build matrix may be called from a release workflow through `workflow_call`; same-repository reusable workflow references use `./.github/workflows/...`. | [GitHub — Reuse workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows) |
| Artifact transfer | Build jobs upload artifacts, dependent jobs download them, and artifact validation occurs before publication. | [GitHub — Store and share data with workflow artifacts](https://docs.github.com/en/actions/tutorials/store-and-share-data) |
| Flutter deployment | Flutter maintains separate deployment guidance for Web, Android, iOS, Windows, macOS, Linux, and continuous delivery; this project must preserve build/runtime/device distinctions. | [Flutter — Deployment](https://docs.flutter.dev/deployment) |
| media_kit native split | `media_kit`, `media_kit_video`, and `media_kit_libs_video` are separate packages; the native video package supplies libmpv/FFmpeg-based native libraries. | [media_kit upstream repository](https://github.com/media-kit/media-kit) |
| hls.js | The vendored Web HLS library is covered by the upstream Apache License 2.0 notice retained in `build/web/vendor/hlsjs-LICENSE`. | [hls.js upstream LICENSE](https://github.com/video-dev/hls.js/blob/master/LICENSE) |
| FFmpeg | FFmpeg’s legal page distinguishes LGPL 2.1-or-later from optional GPL components and describes source-offer obligations for shipped binaries. | [FFmpeg License and Legal Considerations](https://www.ffmpeg.org/legal.html) |

These sources support automation and validation design only. They do not establish runtime IPTV acceptance, signing, notarization, store publication, physical audio, or a public production release.
