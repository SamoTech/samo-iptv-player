# README Badge Strategy

## Principles

Badges are public claims. A badge is included only when its endpoint dynamically reflects a real repository or workflow state. Static success badges, manually maintained test counts, and badges for unavailable releases or platform builds are prohibited.

## Active high-signal badges

The README may use the following Shields.io GitHub metadata endpoints, which dynamically read the public repository:

| Signal | Markdown image endpoint | Why it is safe now |
|---|---|---|
| License | `https://img.shields.io/github/license/SamoTech/samo-iptv-player` | Repository metadata |
| Last commit | `https://img.shields.io/github/last-commit/SamoTech/samo-iptv-player` | Repository metadata |
| Commits | `https://img.shields.io/github/commit-activity/t/SamoTech/samo-iptv-player` | Repository history |
| Stars | `https://img.shields.io/github/stars/SamoTech/samo-iptv-player` | Public repository metric |
| Forks | `https://img.shields.io/github/forks/SamoTech/samo-iptv-player` | Public repository metric |
| Issues | `https://img.shields.io/github/issues/SamoTech/samo-iptv-player` | Public repository metric |
| Pull requests | `https://img.shields.io/github/issues-pr/SamoTech/samo-iptv-player` | Public repository metric |
| Repository size | `https://img.shields.io/github/repo-size/SamoTech/samo-iptv-player` | Public repository metric |

## Deferred badges

GitHub Actions, tests, analyzer, CodeQL, security, platform builds, Web deployment, latest release, GitHub release, downloads, and coverage badges remain deferred until the corresponding workflow or artifact exists. A badge endpoint that points at a missing workflow would be a misleading claim and is not added.

Visitor counters, unique visitors, country distribution, and traffic/location badges are also deferred. GitHub README-compatible public APIs do not provide verified visitor geography in the current project evidence. No third-party tracking is added merely for vanity; a future privacy review must cover collection, cookies, retention, and opt-out behavior before any analytics service is adopted.

## Maintenance

When a workflow is added, use the GitHub-native workflow badge format documented by GitHub: `https://github.com/OWNER/REPOSITORY/actions/workflows/WORKFLOW-FILE/badge.svg`, scoped to `main` when appropriate [1]. Use Shields.io for dynamic repository metadata [2]. Review this file and README together at every release/CI milestone.

## References

[1]: https://docs.github.com/en/actions/how-tos/monitor-workflows/add-a-status-badge "GitHub Actions workflow status badges"
[2]: https://shields.io/ "Shields.io dynamic badge service"
