# Vercel MAG/Stalker Smart Import Boundary — 2026-08-19

## Scope

This record addresses the report that a provider entered through Smart Import on the Vercel Web deployment was not saved. The supplied screenshot is a MAG/Stalker portal URL with a MAC address, not an M3U or Xtream provider.

## Diagnosis

The screenshot’s source is classified as `MAG / Stalker`. In the current architecture, MAG/Stalker is a provider/control-plane protocol and requires an authorized portal-specific transport before authentication, persistence, and catalogue loading can occur. The configured `EvidenceBoundedMagTransport` intentionally rejects production portal handshakes with the message: `MAG/Stalker transport requires an authorized portal-specific implementation; production compatibility is not verified.` Provider registration persists only after adapter authentication succeeds, so a rejected MAG handshake is correctly not saved.

This behavior is not a Web database write failure. The supported M3U/Xtream registration path remains backed by the Drift Web persistence store; the screenshot’s MAG path is blocked before the persistence commit by design.

## Repair

Commit `921185569c409e163d78a475fdd0bf1e73322d7c` changed Smart Import so production MAG/Stalker sources remain detectable and MAC-reviewable, but the add action is disabled and labeled `Unavailable on this build`. Commit `dfefcd1877f349bce6964eeaa411dea0f716ffe4` corrected the warning refresh after MAC entry. The warning now reads: `MAG/Stalker cannot be added in this build: production transport requires an authorized portal-specific implementation, which is not verified.` No portal request, credential forwarding, proxy, or relay was introduced.

## Verification

The first repair deployment for `9211855` reached READY on Vercel at `samo-iptv-player-7btk7xgsx-samotechs-projects.vercel.app`; the canonical alias was opened and the MAG source classified correctly with the add action labeled `Unavailable on this build`. The second repair deployment for `dfefcd1` was observed in Vercel state `BUILDING` at the time of this record, URL `samo-iptv-player-5bhbk62b4-samotechs-projects.vercel.app`.

The locally rebuilt Web bundle verified the complete post-MAC state: the button remained disabled and the warning changed to the accurate production-transport-unavailable message. The local quality gate passed formatting, analyzer, 95 Flutter tests, Web release build, JSON validation, and diff checks.

## Limitation

This record does not claim production MAG/Stalker compatibility or provider persistence for unauthorized portals. To test persistence on Vercel, use a supported public M3U/Xtream fixture or an authorized MAG transport that is separately implemented and verified.

## Final deployed verification

The follow-up deployment `dpl_nr7whamdfQPXMJm7JixDfzjiFvR7` for commit `dfefcd1877f349bce6964eeaa411dea0f716ffe4` reached `READY` and owns the canonical aliases `samo-iptv-player.vercel.app`, `samo-iptv-player-samotechs-projects.vercel.app`, and `samo-iptv-player-git-main-samotechs-projects.vercel.app`.

On `https://samo-iptv-player.vercel.app`, the supplied source `http://45.159.94.49:8080/c/00:1a:79:48:4f:95` was classified as `MAG / Stalker`. After entering MAC `00:1a:79:48:4f:95`, the deployed review state displayed `MAG/Stalker cannot be added in this build: production transport requires an authorized portal-specific implementation, which is not verified.` The action was labeled `Unavailable on this build` and was disabled. No provider was added, which is the intentional safe outcome for this unsupported production transport.
