# Tasks 50–51 Local Deployment Evidence

Date: 2026-08-19

## Scope

This evidence covers repository-owned Web deployment configuration and local deployment preparation only. It does not claim a public URL, Cloudflare deployment, phone-browser result, or production release.

## Implementation inspected

- `.github/workflows/flutter-web-deploy.yml`: build, validate, deploy through Wrangler, emit exact commit/workflow/build metadata, and run post-deployment health check.
- `web/_headers`: COOP, COEP, MIME/security headers.
- `web/_redirects`: Flutter SPA fallback.
- `scripts/validate_web_deployment.py`: HTTP status, required assets, MIME, COOP/COEP, and nosniff checker.
- `scripts/serve_web_build.py`: controlled local server matching the deployment header contract.

## Verification commands and results

| Check | Result |
|---|---|
| `dart format lib test` | PASS; 52 files formatted, 0 changed |
| `flutter analyze` | PASS; no issues |
| `flutter test` | PASS; 80 tests |
| `flutter build web --release` | PASS |
| Required Web assets | PASS: `index.html`, `flutter_bootstrap.js`, `main.dart.js`, `sqlite3.wasm`, `drift_worker.js` |
| `_headers` and `_redirects` copied into build | PASS |
| WASM MIME configuration | PASS: `application/wasm` |
| Workflow validation | PASS; 5 workflows valid |
| Python syntax | PASS for deployment and local-server scripts |
| JSON/governance/artifact shell checks | PASS |
| `git diff --check` | PASS |
| Local HTTP asset health | PASS; all five required endpoints HTTP 200 |
| Local required headers | PASS after fix; COOP `same-origin`, COEP `require-corp`, nosniff `nosniff` |

## Fix and re-verification

The first local HTTP check returned `required_headers_ok: false` because the controlled local server did not emit `X-Content-Type-Options: nosniff`, although the Cloudflare `_headers` file already required it. The server was updated to emit nosniff, `Referrer-Policy: no-referrer`, and `X-Frame-Options: DENY`; it was then restarted directly and the health checker returned:

```json
{
  "status": "PASS",
  "http_and_assets_ok": true,
  "required_headers_ok": true,
  "commit": "f83decb",
  "workflow_run": "local",
  "build_version": "development"
}
```

## Boundary

Tasks 50 and 51 are locally verified. Tasks 52 and 53 remain blocked until the repository owner configures Cloudflare Pages project/secrets and a real public deployment exists.
