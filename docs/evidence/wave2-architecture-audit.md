# Wave 2 Architecture and Security Boundary Audit

**Audit date:** 2026-08-20  
**Repository:** `SamoTech/samo-iptv-player`  
**Baseline under modification:** `46cde4d` plus uncommitted Wave 2 changes

## Static checks

The presentation tree contains no runtime protocol detection, URL-prefix dispatch, or raw stream URL routing. The only `https://` occurrence in the presentation layer is the static provider-form hint `https://server.example/player_api.php` in `provider_setup_dialog.dart`; it is not executable routing logic.

The only application-layer raw stream URL access is the approved `ResolvedStreamResolver` boundary, where a nullable catalogue URL is validated and converted into a typed `ResolvedStream`. No other application or presentation code accesses `stream.url` or converts it to a playback URL.

No `unresolved.invalid` placeholder exists in production `lib`. No IPTV proxy, CORS relay, credential-forwarding proxy, or SSRF endpoint is implemented. The scan’s `cors` and `proxy/relay` matches are diagnostic taxonomy/comments documenting that these paths are unsupported and must not be added; they are not transport implementations.

## Boundary conclusion

The architecture remains `ProviderAdapter → ResolvedStream → CapabilityResolver → BackendSelector → PlaybackSession → PlaybackBackend`. The new `PlaybackSession` is the single lifecycle owner; `PlayerScreen` drives session methods and receives sanitized state callbacks. The verified Web HLS engine remains unchanged.

## Verification command

```bash
grep -RIn --exclude-dir=.git --exclude='provider_setup_dialog.dart' -E 'startsWith\\(|contains\\([^)]*(rtsp|m3u8|udp|rtmp|srt)|StreamProtocolDetector|protocol\\s*==' lib/presentation
grep -RIn --exclude-dir=.git --exclude='resolved_stream_resolver.dart' -E '\\.stream\\.url|stream\\.url|url\\.toString\\(\\)' lib/application lib/presentation
grep -RIn --exclude-dir=.git --exclude-dir=build --exclude-dir=.dart_tool 'unresolved\\.invalid' lib
```

All checks passed after excluding only the documented approved boundaries.
