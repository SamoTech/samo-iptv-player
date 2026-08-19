# Vercel Deployment Research

Date: 2026-08-19 UTC

## Official sources consulted

1. [Deploying GitHub Projects with Vercel](https://vercel.com/docs/git/vercel-for-github)
2. [Static Configuration with vercel.json](https://vercel.com/docs/project-configuration/vercel-json)
3. [Rewrites on Vercel](https://vercel.com/docs/routing/rewrites)
4. [Vercel 404/routing guidance](https://vercel.com/kb/guide/why-is-my-deployed-project-giving-404)
5. [Vercel custom 404 guidance](https://vercel.com/kb/guide/custom-404-page)
6. [Vercel CLI deployment](https://vercel.com/docs/cli/deploy)
7. [Flutter Web deployment](https://docs.flutter.dev/deployment/web)

## Evidence-backed findings

Vercel for GitHub automatically deploys repository pushes, creates preview deployment URLs, and promotes the production branch according to project settings. It also exposes Git system variables including the deployed commit SHA. This supports native Git integration for the public development/test runtime.

A root `vercel.json` can define `buildCommand`, `installCommand`, `outputDirectory`, `headers`, and `rewrites`. Vercel’s documented header structure is an array of path-matching rules with key/value response headers. Vercel’s documented SPA guidance requires an explicit catch-all rewrite to `/index.html` for client-side routes; a deployment being Ready is not proof that routing works.

Vercel’s official GitHub documentation also describes a GitHub Actions + Vercel CLI path using `vercel build` and `vercel deploy --prebuilt`, but that path requires Vercel credentials stored as GitHub Actions secrets. The repository’s current GitHub token cannot enumerate Actions secret names (HTTP 403), so native Vercel Git integration is the lower-credential architecture if Vercel can execute the pinned Flutter build command.

The Vercel research does not prove that Flutter is a first-class Vercel framework preset. Therefore the repository must explicitly configure a custom build command and output directory, install/use the pinned Flutter SDK in the build script, and verify the actual public deployment rather than relying on configuration files alone.

## Architecture consequence

The selected candidate is **native Vercel Git integration with a repository-owned Vercel build script**, plus GitHub Actions static/local validation. GitHub push triggers Vercel’s automatic deployment; the Vercel build runs the pinned Flutter source build and emits `build/web`; Vercel serves the static output with `vercel.json` headers and SPA rewrites; the health checker probes the actual URL. If the Vercel build environment cannot complete the Flutter build, the evidence must classify the failure and switch to a credentialed prebuilt CLI path only if the required owner-provided GitHub secrets are available.
