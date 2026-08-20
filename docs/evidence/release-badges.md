# Phase 9 Release Badges and Visitor Visibility

README badges are limited to established endpoints whose destination and metric meaning are explicit. No counter is hardcoded.

| Category | Badge source | Metric meaning | Destination/validation |
|---|---|---|---|
| Build | GitHub Actions `flutter-ci.yml` badge | Current workflow status for the `main` branch | Links to the workflow; endpoint validated by HTTP badge check |
| Security | GitHub Actions `security.yml` badge | Current security workflow status for the `main` branch | Links to the workflow; endpoint validated by HTTP badge check |
| Release | Shields GitHub latest-release badge | Latest GitHub Release tag, when a release exists | Links to GitHub Releases; currently no release is claimed |
| Downloads | Shields GitHub total-downloads badge | GitHub Release asset download count | Links to GitHub Releases; currently reflects the repository’s actual release state |
| Repository | Shields stars, forks, issues badges | GitHub repository counters | Links to the corresponding repository pages |
| Project | Shields Flutter and Dart version badges | The repository’s pinned Flutter/Dart toolchain versions | Links to official Flutter and Dart sites |
| Web | Shields website badge | HTTP website availability for the verified Vercel URL | Links to the actual Vercel Web application |
| Activity | Shields last-commit badge | Timestamp of the latest repository commit | Links to the commit history |
| Visitors | `visitor-badge.laobi.icu` project-page badge | Anonymous project-page view count for `SamoTech.samo-iptv-player` | Links to the badge provider; no IPTV credentials or user-level provider data are collected |

## Validation rules

The badge check verifies that each image URL returns a successful response, each destination resolves to the intended repository, workflow, release, official toolchain, or Web URL, and the label does not claim a different metric. If a third-party visitor or download endpoint becomes unavailable or changes semantics, it must be removed or replaced with a documented equivalent rather than hardcoded or silently reinterpreted.

## Privacy boundary

Visitor visibility is project-level and anonymous. The repository does not collect provider usernames, passwords, tokens, stream URLs, cookies, authorization headers, or IPTV session data through badges, Vercel Web deployment checks, or release metadata.
