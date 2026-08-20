# Third-Party Notices

SamoTech IPTV Player is distributed under the MIT License in `LICENSE`. This file records the dependency license review for the Phase 9 release track. It is not legal advice.

## Direct Dart and Flutter packages

The following versions are pinned by `pubspec.lock` and were checked against the package license files in the local pub cache during Phase 9.

| Package | Version | License status | Evidence |
|---|---:|---|---|
| `cupertino_icons` | 1.0.8 | MIT | Package metadata and lockfile |
| `flutter_riverpod` | 3.4.2 | MIT | Cached package `LICENSE` |
| `xml` | 7.0.1 | MIT | Cached package `LICENSE` |
| `drift` | 2.34.3 | MIT | Cached package `LICENSE` and notices |
| `drift_flutter` | 0.3.1 | MIT | Cached package `LICENSE` |
| `flutter_secure_storage` | 11.0.0 | MIT | Cached package `LICENSE` |
| `media_kit` | 1.2.6 | MIT | Cached package `LICENSE` |
| `media_kit_video` | 2.0.1 | MIT | Cached package `LICENSE` |
| `media_kit_libs_video` | 1.0.7 | MIT package license | Cached package `LICENSE`; bundled native component provenance remains separately documented below |
| `http` | 1.6.0 | BSD-3-Clause | Package metadata |
| `web` | 1.1.1 | BSD-3-Clause | Package metadata |

Transitive packages are resolved through `pubspec.lock` and are included in the dependency metadata artifact produced by Flutter CI. The release workflow must not publish a production artifact if a high-severity dependency or license finding is unresolved.

## Vendored hls.js

The Web build includes hls.js 1.7.0 at `build/web/vendor/hls.min.js`. The accompanying `build/web/vendor/hlsjs-LICENSE` notice is retained with the Web asset. Upstream hls.js is Apache License 2.0, including the documented derived portions from video.js’s HLS library.

## Native media components

`media_kit_libs_video` supplies native video libraries built around libmpv and FFmpeg. The package itself is MIT-licensed, but the exact native binary configuration and corresponding source-offer materials are not represented by the package’s single top-level license file. FFmpeg’s upstream legal guidance states that FFmpeg is LGPL 2.1-or-later unless optional GPL components are enabled; the applicable obligation depends on the shipped binary configuration.

Accordingly, Phase 9 records the native binary license audit as **PARTIAL / BLOCKED_EXTERNAL for public production distribution** until the exact `media_kit_libs_video` binary provenance, FFmpeg configuration, libmpv notices, and corresponding source-offer materials are attached to the release package. No public production release or signed store publication is claimed from this repository checkpoint.

## Audit conclusion

The direct-package and vendored-Web license records are present. The native binary audit has an explicit external prerequisite rather than an invented compliance claim. The project remains distributable for controlled CI/artifact validation only until the native media license materials and publication authorization are independently completed.

## References

[1]: https://github.com/media-kit/media-kit "media_kit upstream repository and package split"
[2]: https://github.com/video-dev/hls.js/blob/master/LICENSE "hls.js Apache License 2.0 notice"
[3]: https://www.ffmpeg.org/legal.html "FFmpeg license and legal considerations"
