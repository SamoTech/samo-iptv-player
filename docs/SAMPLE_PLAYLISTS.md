# Sample Playlists

SamoTech IPTV Player does not bundle a production IPTV service or claim that third-party streams are universally available. The URLs below are **opt-in external test samples** for M3U parsing, provider registration, category rendering, health checks, error handling, and controlled playback experiments. They are not bundled into the application and are not evidence of a commercial IPTV service.

The official [iptv-org repository](https://github.com/iptv-org/iptv) describes itself as a collection of publicly available IPTV channel links and states that it stores no video files.[1] The official playlist index publishes separate category, language, and country playlist URLs.[2] The destination streams are external and may be geo-blocked, offline, rate-limited, require browser/provider-specific behavior, or be subject to rights restrictions outside SamoTech IPTV Player’s control.

## Bounded validation matrix

The following nine URLs were checked on **2026-08-19 UTC** by `scripts/validate_iptv_org_matrix.py`. The validator used no credentials, read at most 2 MiB of each M3U playlist, probed at most two stream URLs per list with bounded `HEAD` requests, followed redirects, and never downloaded media bodies. HTTP 200 for a playlist or stream endpoint means only that the HTTP request returned successfully; it does not prove decoded playback.

| Scope | List | URL | Playlist HTTP | Parsed entries | Bounded probe observation |
|---|---|---|---:|---:|---|
| Category | Public | [`categories/public.m3u`](https://iptv-org.github.io/iptv/categories/public.m3u) | 200 | 38 | One sampled endpoint returned 200 in the expanded run; earlier public-only evidence recorded 403/geo-blocked results as well |
| Category | News | [`categories/news.m3u`](https://iptv-org.github.io/iptv/categories/news.m3u) | 200 | 942 | 200, 200 |
| Category | Weather | [`categories/weather.m3u`](https://iptv-org.github.io/iptv/categories/weather.m3u) | 200 | 18 | Bounded probes timed out; not classified as playback failure |
| Country | United Kingdom | [`countries/uk.m3u`](https://iptv-org.github.io/iptv/countries/uk.m3u) | 200 | 314 | Bounded probes timed out; one earlier run returned 405 for HEAD |
| Country | United States | [`countries/us.m3u`](https://iptv-org.github.io/iptv/countries/us.m3u) | 200 | 1,452 | 405, 200; 405 indicates method behavior, not decoded playback |
| Country | Germany | [`countries/de.m3u`](https://iptv-org.github.io/iptv/countries/de.m3u) | 200 | 294 | 403 |
| Language | English | [`languages/eng.m3u`](https://iptv-org.github.io/iptv/languages/eng.m3u) | 200 | 2,973 | One sampled endpoint returned 405 for HEAD |
| Language | French | [`languages/fra.m3u`](https://iptv-org.github.io/iptv/languages/fra.m3u) | 200 | 459 | 403, 404 |
| Language | Spanish | [`languages/spa.m3u`](https://iptv-org.github.io/iptv/languages/spa.m3u) | 200 | 2,235 | 200 and one bounded probe timeout in the first run; no decoded frame claim |

This matrix is a **sample of the official index**, not an exhaustive check of every category, country, language, subdivision, or city list. Counts and endpoint responses are time-dependent. A list can parse successfully while individual channels are unavailable, geo-blocked, or incompatible with a particular playback backend.

## How to use the samples

To exercise one sample, open **Settings → Smart Import**, paste the URL, run **Detect source**, review the displayed M3U proposal, and choose **Validate and add**. Then inspect the provider catalogue, category filtering, health result, and error state. Use a sample only where its external stream destinations are lawful and authorized for your location and use case. No credentials are required by these playlist URLs themselves.

For playback investigation, use the controlled same-origin MP4 fixture as the baseline. Do not depend exclusively on iptv-org streams. The current evidence distinguishes successful M3U parsing and provider/catalogue registration from HLS manifest/segment/codec/browser playback; an HTTP 200 response or a player route is not a decoded-frame result.

The reproducible matrix output is maintained in [`docs/evidence/iptv-org-matrix-validation.json`](evidence/iptv-org-matrix-validation.json). The original public-category evidence remains in [`docs/evidence/iptv-org-public-validation.json`](evidence/iptv-org-public-validation.json), and the official-source research is in [`docs/evidence/task43-official-research.md`](evidence/task43-official-research.md). The application does not copy any external playlist into the product bundle.

## References

[1]: https://github.com/iptv-org/iptv "iptv-org official repository README"
[2]: https://raw.githubusercontent.com/iptv-org/iptv/master/PLAYLISTS.md "iptv-org official playlist index"
