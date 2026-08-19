# Web Deployment Decision

## Decision status

**Selected architecture:** GitHub Actions → Flutter Web release build → Cloudflare Pages Direct Upload through Wrangler.  
**Purpose:** Development/test Web preview for remote phone-browser runtime feedback.  
**Production status:** Not a production release, not a signed release, not a commercial IPTV service, and not final migration acceptance.

## Why this architecture fits

The deployment must be GitHub-driven, automatic on pushes to `main`, manually dispatchable, publicly reachable over HTTPS, able to serve Flutter’s SPA assets and Drift’s Web assets, and able to preserve `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp`. Cloudflare Pages supports a repository `_headers` file for custom response headers and Wrangler Direct Upload from GitHub Actions.[1] The workflow will deploy the exact checked-out commit, publish the Wrangler deployment URL in the workflow summary, and run a post-deployment HTTP check against the root, Flutter bootstrap, JavaScript, WASM, and Drift worker assets.

The repository currently has no configured GitHub Pages site, no Cloudflare project metadata, no Vercel or Netlify configuration, and no usable evidence that the required Cloudflare credentials/project variable are available. Therefore implementation can be prepared and validated locally, but successful deployment remains blocked until the repository receives the required external configuration through GitHub Actions secrets/variables. No URL is invented.

## Options evaluated

| Approach | Fit and tradeoffs | Cost | Setup complexity |
|---|---|---:|---:|
| Cloudflare Pages Direct Upload | Supports `_headers`, SPA/static assets, HTTPS Pages URLs, Wrangler GitHub Action, deployment URL output, and branch/preview deployments. Requires a Pages project plus `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, and a project-name variable. | Provider plan dependent; no repository-side cost claim | Medium |
| Vercel | Supports custom response headers and GitHub-driven deployments through Vercel configuration. Requires a Vercel project/token or external integration, neither of which is configured here. | Provider plan dependent; no repository-side cost claim | Medium |
| GitHub Pages | Public repositories can deploy through a custom GitHub Actions workflow and GitHub Pages supports standard MIME types. However, the official documentation states that custom MIME types cannot be specified per repository, and the repository has no evidence that Pages can preserve the required COOP/COEP response headers. Under the authoritative specification, this cannot be the final Drift runtime host unless deployed header checks prove otherwise. | GitHub Actions is free for public repositories within applicable limits | Low for static hosting, unacceptable until headers are proven |

Cloudflare Pages is selected because it directly supports the required header configuration and the official CI path. Vercel remains a viable fallback if Cloudflare credentials/project setup is unavailable. GitHub Pages remains a lighter static-hosting comparison, but it is not selected for the final runtime because the required headers must be verified rather than assumed.

## Required external prerequisites

An owner or repository administrator must create a Cloudflare Pages project, record its project name in the repository variable `CLOUDFLARE_PAGES_PROJECT`, and add the following GitHub Actions secrets without placing them in source files:

| Name | Purpose |
|---|---|
| `CLOUDFLARE_ACCOUNT_ID` | Cloudflare account identifier used by Wrangler |
| `CLOUDFLARE_API_TOKEN` | Scoped Cloudflare API token with Pages Edit permission |
| `CLOUDFLARE_PAGES_PROJECT` | Repository variable naming the existing Pages project |

The official Cloudflare guide documents the Pages Edit token permission and the account/project parameters for `wrangler pages deploy`.[1] The workflow deliberately fails with a clear configuration error when these values are unavailable; it does not print secrets and does not fabricate deployment success.

## Runtime and rollback behavior

Every push to `main` runs the Web build and deployment workflow. `workflow_dispatch` supports a controlled redeployment of the checked-out branch. The deployment command uses the exact `GITHUB_SHA`; the health-check evidence records commit, workflow run, build version, URL, timestamp, HTTP status, required headers, assets, and limitations under `docs/evidence/web-deployment/<commit>.md` when deployment succeeds.

Cloudflare Pages retains deployment history and provides deployment URLs. Rollback is therefore a controlled redeployment of a previously verified commit through the same workflow; no manual artifact upload or modified local build is permitted. Until the first successful deployment has been verified, README must not contain a fabricated URL.

## Header and asset policy

`web/_headers` applies COOP, COEP, `X-Content-Type-Options`, referrer policy, and frame protection to static responses, and explicitly declares `application/wasm` for `.wasm` assets. `web/_redirects` provides the Flutter SPA fallback. The deployed health checker verifies `/`, `/flutter_bootstrap.js`, `/main.dart.js`, `/sqlite3.wasm`, and `/drift_worker.js`, including status, content type, and response headers.

This deployment task does not close native runtime, physical-device smoke, profile-mode performance, universal HLS, signing, release, or final parity. It creates a development runtime environment for investigating those remaining boundaries.

## References

[1]: https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/ "Cloudflare Pages Direct Upload with continuous integration"
[2]: https://developers.cloudflare.com/pages/configuration/headers/ "Cloudflare Pages custom response headers"
[3]: https://github.com/cloudflare/wrangler-action "Official Cloudflare Wrangler GitHub Action"
[4]: https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site "GitHub Pages site creation and MIME-type guidance"
