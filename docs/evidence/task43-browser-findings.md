# Task 43 Browser Verification Findings

## Environment

The release bundle was served locally at `http://127.0.0.1:8080/` using `scripts/serve_web_build.py`, with `Content-Type: application/wasm` for the WASM asset and `Cross-Origin-Opener-Policy: same-origin` plus `Cross-Origin-Embedder-Policy: require-corp` headers.

## Observed results

The Flutter Web application loaded successfully and rendered the Samo IPTV Player shell with Live TV, Movies, Series, EPG, Favorites, History, and Settings destinations. Browser console output reported:

`Drift Web persistence: implementation=WasmStorageImplementation.opfsLocks; missingFeatures={MissingBrowserFeature.dedicatedWorkersInSharedWorkers}`

This is runtime evidence that the configured WASM and worker assets loaded and that Drift selected a persistent OPFS implementation in the browser under the supplied headers. The browser reports that dedicated workers inside shared workers are unavailable; this is a capability diagnostic, not an application failure.

The browser automation viewport exposed the Flutter-rendered navigation visually but did not expose semantic interactive element indices. Coordinate navigation was attempted; further CRUD/reload verification requires a stable interactive test surface or direct browser console instrumentation.

## Boundary

No provider credentials or real IPTV service was used. No playback fixture was started in this checkpoint. The current evidence verifies Web shell startup, Drift asset loading, and selected persistence implementation only; it does not yet prove application CRUD/reload behavior or media_kit playback runtime.

## Semantic interaction

Enabling the Flutter accessibility placeholder exposed semantic nodes for all seven navigation tabs. The Settings tab opened successfully via semantic element index 7 and exposed Provider manager and Smart Import controls. This makes the browser flow deterministic without coordinate-only interaction.

## Synthetic Smart Import attempt

The Settings semantic surface opened Smart Import successfully. A synthetic extended M3U was entered without real credentials or network access:

```text
#EXTM3U
#EXTINF:-1 tvg-id="synthetic-channel" group-title="Synthetic",Synthetic Channel
https://example.invalid/synthetic.m3u8
```

The dialog exposed Detect source, Cancel, and Validate and add semantics. The next step is to run detection and observe whether the application can add the local synthetic provider through the real persistence adapter.

## Synthetic provider add

The local HTTP URL was detected as `M3U playlist` with host summary `m3u:127.0.0.1:8080 · 127.0.0.1`. Validate and add completed successfully. The dialog reported: `M3U playlist added. Provider health was checked; capabilities are now active in the shell.`

This confirms the Web application executed the real M3U HTTP transport, provider validation/health path, and persistence write path using only the local synthetic fixture. The next verification is to dismiss the dialog, confirm the provider appears in the shell, reload the page, and confirm it remains available.

## Reload result

After dismissing Smart Import, the Settings screen reported `1 provider(s) registered in the current session.` The page was then reloaded. Drift again reported `WasmStorageImplementation.opfsLocks`, confirming the same persistent storage mode reopened, but the initial Live TV screen displayed `Register a provider to load Live TV channels.` and did not visibly show the provider as active.

This indicates that Web database asset loading and database opening work, while application startup hydration/active-provider restoration is not yet proven and may be incomplete. This is recorded as a product/runtime finding rather than being treated as successful CRUD/reload persistence.

## Successful reload hydration

After rebuilding with startup hydration and reloading the same origin, the first frame briefly showed the empty state while asynchronous hydration ran. A subsequent browser view showed the active provider header `Provider: m3u:127.0.0.1:8080`, the Live TV category selector, and the persisted synthetic channel `Synthetic Channel`. This confirms that the provider record and M3U catalogue were restored across reload through the configured Drift Web persistence path.

The distinction is intentional: immediate first paint may precede hydration, while the settled state is restored. The browser console continued to report `WasmStorageImplementation.opfsLocks` with the known `dedicatedWorkersInSharedWorkers` missing feature diagnostic.

## Rebuilt player integration reload

After the player surface integration was built and served, the same-origin reload again restored the synthetic provider and `Synthetic Channel` after asynchronous startup hydration. The active provider header and catalogue row were visible, confirming the player integration did not regress Web persistence or provider restoration.

## Player surface

With semantics enabled, activating `Synthetic Channel` opened a media_kit-backed player route with Back, video surface, Pause, Stop, and a `00:00 / 00:00` playback group. The first attempt used `example.invalid` intentionally and therefore cannot prove successful media decoding; it did prove that provider stream resolution and the player route/surface were reached without a crash.

For a controlled playback retry, the served synthetic M3U fixture was changed to the official media_kit documentation sample MP4 URL. This uses no IPTV credentials and is not a production provider. The persisted provider source URL remains the same, so a subsequent catalogue reload should pick up the updated fixture content.

## Controlled browser playback retry

The reloaded persisted channel row opened the player surface again using the updated official media_kit sample URL. The route exposed Back, Pause, Stop, a video surface, and the player semantic group. At the immediate observation point the progress label remained `00:00 / 00:00` and the surface was black, so the next step is to inspect media_kit/browser console errors and allow the source more time to load. This must not be labeled successful decoding without a positive runtime signal.

## Playback observation

The official sample URL responded successfully to a direct HEAD request with `200`, `content-type: video/mp4`, byte ranges, and a 13.4 MB content length. In the browser player route, the console showed no explicit media error, but a DOM inspection found no HTML `video` or `audio` element, while the player remained at `00:00 / 00:00` with a black surface. This indicates the current browser checkpoint proves route/surface construction and controlled stream dispatch, but not successful media decoding. Media_kit Web playback remains runtime-unverified until a positive ready/position/completion signal or equivalent fixture instrumentation is observed.

## Same-origin fixture preparation

The official media_kit sample was downloaded to the ephemeral Web build as `sample.mp4` and the served synthetic M3U now points to `http://127.0.0.1:8080/sample.mp4`. The hydrated catalogue still exposes the persisted Synthetic Channel row and semantics index 10 for the row action.

## Positive Web playback evidence

The same-origin controlled fixture produced positive browser runtime evidence. On opening the channel, the player semantic group reported `00:00 / 01:00` and the video surface displayed a decoded frame from the official media_kit sample. After a short wait, the displayed frame advanced to a different video frame while the player controls remained active. This verifies Web stream dispatch, media_kit Web decoding/rendering, player-surface construction, and basic playback progression in the local controlled browser environment.

The test used only a locally served copy of the official media_kit sample MP4 and no IPTV credentials or unauthorized provider. It does not establish codec support for every IPTV stream, device/browser combination, or native platform runtime.

## iptv-org browser test setup

The existing persisted synthetic provider remained available after returning from the player surface. Settings exposed Smart Import with one provider registered, providing a deterministic path to add the official iptv-org public-category URL as a second external sample provider.

## Smart Import of iptv-org sample

Smart Import was opened from Settings and populated with the stable official sample URL:

`https://iptv-org.github.io/iptv/categories/public.m3u`

No username, password, MAC address, or other credentials were supplied. Detection and validation will be recorded separately because individual channels may be geo-blocked or temporarily unavailable.

## iptv-org provider registration

Smart Import detected `M3U playlist` with summary `m3u:iptv-org.github.io · iptv-org.github.io`. Validate and add completed successfully, and the shell reported two providers registered with the active provider header `m3u:iptv-org.github.io`. The application reported that provider health was checked and capabilities were active. This verifies the official list can exercise the real Smart Import, M3U transport, persistence, and provider health paths; it does not claim all 38 destination streams are playable.

## iptv-org catalogue loading

After dismissing Smart Import and opening Live TV, the active provider was `m3u:iptv-org.github.io`. The Flutter Web shell loaded the public-category catalogue and exposed the expected channel rows, including `3Cat Càmeres del temps`, channels marked `[Geo-blocked]`, and category groups such as Public, News, Weather, General, Kids, and Series. The observed list corresponds to the 38-entry bounded validation snapshot and demonstrates real M3U parsing/category rendering from the external iptv-org URL.

## iptv-org HLS playback attempt

The first iptv-org public-category channel, `3Cat Càmeres del temps (1080p)`, opened through provider stream resolution into the player route. The player showed an active buffering state with no decoded frame and `00:00 / 00:00` after the observation interval. This endpoint was HTTP 200 and HLS-typed in the bounded probe, but browser playback did not produce positive decode evidence in this environment. The result is retained as a valid runtime failure/buffering-path observation and is not counted as successful HLS playback.
