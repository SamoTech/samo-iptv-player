# Web Deployment Decision

## Current decision

**Selected platform:** Vercel
**Purpose:** Public Flutter Web development/runtime environment for phone-browser testing and HLS investigation.
**Deployment source:** GitHub repository `SamoTech/samo-iptv-player`.
**Deployment mode:** Automatic Vercel Git integration on repository pushes.
**Production release:** **NOT claimed.**
**Final migration:** **NOT claimed.**

This Vercel decision supersedes the earlier Cloudflare Pages decision for the active deployment path. The previous Cloudflare configuration, workflow, local header contract, and evidence remain in the repository as historical evidence and are not silently deleted or rewritten.

## Architecture selection

The required runtime chain is:

> GitHub push → Vercel Git deployment → pinned Flutter Web build → Vercel static output → public HTTPS URL → health check → browser/HLS feedback loop.

The AI Team evaluated three routes:

| Approach | Fit and tradeoffs | Credential/setup boundary |
|---|---|---|
| Native Vercel Git integration with repository build script | Selected. Vercel automatically deploys GitHub pushes and provides preview/production deployment URLs. A repository-owned script installs the pinned Flutter SDK, runs formatting/analyzer/tests, builds Web, and emits `build/web`; `vercel.json` declares the output, headers, and SPA rewrite. | Requires Vercel Git access to the repository and a linked Vercel project; no Vercel token is stored in GitHub source or repository secrets. |
| GitHub Actions → Vercel CLI prebuilt deployment | Viable fallback. GitHub Actions can run `vercel build` and `vercel deploy --prebuilt`, which gives CI control over build/test and deployment. | Requires owner-configured `VERCEL_TOKEN`, `VERCEL_ORG_ID`, and `VERCEL_PROJECT_ID` GitHub secrets. Current GitHub API access cannot enumerate Actions secret names (HTTP 403), so this is not the primary route. |
| Hybrid Git integration plus CLI deployment | Unnecessary duplication for this development runtime. It would create competing deploy triggers and two sources of deployment truth. | Rejected unless native Vercel Git cannot build the pinned Flutter source. |

Native Vercel Git integration is selected because it satisfies automatic GitHub synchronization without depending on inaccessible GitHub Actions secret metadata. The repository still retains GitHub Actions validation for formatting, analyzer, tests, Web asset checks, governance, and security boundaries. The deployment itself remains Vercel-owned and automatic.

## Vercel build contract

The repository root contains `vercel.json` and `scripts/vercel_build.sh`. The Vercel build script downloads the pinned Flutter 3.47.0 Linux SDK into a build cache when absent, runs `flutter pub get`, formatting validation, analyzer, the complete test suite, and `flutter build web --release`. It validates `index.html`, Flutter bootstrap, `main.dart.js`, `sqlite3.wasm`, `drift_worker.js`, and the Vercel configuration before Vercel serves `build/web`.

The Vercel configuration uses a custom build command and output directory rather than assuming Flutter is a first-class Vercel framework preset. The configuration supplies COOP, COEP, nosniff, referrer, frame-protection, and WASM MIME headers. It also supplies a catch-all `/index.html` rewrite for Flutter client-side navigation. Static asset requests are verified separately against the actual deployment because configuration files alone are not evidence.

## Runtime and environment policy

The linked Vercel project is a **development/test runtime**. Preview deployments are appropriate for branch/testing work, and the verified `main` deployment is available at `https://samo-iptv-player.vercel.app` for public development testing. Neither this Vercel deployment nor its `.vercel.app` URL is a commercial production release, signing result, store publication, or final migration acceptance.

The verified development URL is `https://samo-iptv-player.vercel.app`, backed by deployment `dpl_8hGBmGzVUfQqyse1Ker84gAX18Hj` from commit `116f65ac436949522805470c9fbf61e5ab709913`. The deployment returned `READY`; the HTTP health checker passed required assets, WASM MIME, security headers, and SPA fallback routes; browser startup and Settings/Diagnostics/Provider Manager/Smart Import rendering were observed. Full identity, machine-readable health, browser screenshots, and limitations are recorded under `docs/evidence/web-deployment/116f65ac436949522805470c9fbf61e5ab709913.*`. The URL is a development/test runtime only. No URL may be invented or copied from an unrelated project.

## Security boundary

No Vercel token, organization ID, project ID, provider credential, IPTV password, cookie, authorization header, signed URL, or private provider URL may be committed. Vercel hosting the Flutter application does not solve CORS for third-party HLS providers. No arbitrary IPTV proxy, credential-forwarding endpoint, or SSRF-prone stream proxy will be introduced. HLS remains an evidence investigation; media_kit remains the first backend and no fallback is added without a demonstrated compatibility gap.

## Historical superseded decision

The earlier Cloudflare Pages architecture is preserved in the repository history and in the prior evidence files. Its active status is now:

> **SUPERSEDED BY VERCEL — historical only; do not use Cloudflare Pages, Wrangler, or CLOUDFLARE_* configuration for the active deployment path.**

The historical Cloudflare workflow and files remain useful for auditability and are not evidence of a Vercel deployment.

## References

[1]: https://vercel.com/docs/git/vercel-for-github "Vercel for GitHub automatic deployments and deployment metadata"
[2]: https://vercel.com/docs/project-configuration/vercel-json "Vercel static configuration: build command, output directory, headers, and rewrites"
[3]: https://vercel.com/docs/routing/rewrites "Vercel rewrites"
[4]: https://vercel.com/kb/guide/why-is-my-deployed-project-giving-404 "Vercel SPA fallback and routing verification guidance"
[5]: https://vercel.com/docs/cli/deploy "Vercel CLI deployment"
[6]: https://docs.flutter.dev/deployment/web "Flutter Web release deployment guidance"
[7]: https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/ "Historical Cloudflare Pages direct upload reference"
