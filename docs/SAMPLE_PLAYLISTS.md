# Sample Playlists

SamoTech IPTV Player does not bundle a production IPTV service or claim that third-party streams are universally available. The following URL is an **opt-in external test sample** for M3U parsing, provider registration, category rendering, health checks, error handling, and controlled playback experiments:

```text
https://iptv-org.github.io/iptv/categories/public.m3u
```

The URL is published by [iptv-org](https://github.com/iptv-org/iptv), whose official README describes it as a collection of publicly available channel links and states that the repository stores no video files. The repository identifies its own contribution/license boundary as CC0, but the destination streams are external and may be geo-blocked, offline, rate-limited, or subject to rights restrictions outside the control of SamoTech IPTV Player.

The public-category list was bounded-tested on 2026-08-19 UTC. It returned HTTP 200 with `audio/x-mpegurl`, 38 entries, and 9,481 bytes. Five representative HLS endpoints were probed without downloading media bodies; two returned HTTP 200 and three returned HTTP 403, including entries explicitly labeled geo-blocked. These results are a timestamped test observation, not a lasting availability guarantee.

To test the sample, open **Settings → Smart Import**, paste the URL, run **Detect source**, review the displayed M3U proposal, and choose **Validate and add**. Use the list only where its external stream destinations are lawful and authorized for your location and use case. No credentials are required by the playlist URL itself.

The bounded validation command and recorded results are maintained in [`docs/evidence/iptv-org-public-validation.json`](evidence/iptv-org-public-validation.json) and [`docs/evidence/task43-official-research.md`](evidence/task43-official-research.md). The application does not copy the external playlist into the product bundle.
