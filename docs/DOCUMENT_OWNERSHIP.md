# Document Ownership

| Document or area | Primary owner | Required reviewer | Update rule |
|---|---|---|---|
| `MIGRATION_STATUS.json` | Agent 00 / Automation Agent | Architecture Guardian | Evidence-backed status only; preserve prior blockers |
| `docs/FLUTTER_MIGRATION_TODO.md` | Agent 00 / Product Manager | Migration Analyst | Dependency order changes require rationale |
| `docs/FLUTTER_FEATURE_PARITY_MATRIX.md` | Migration Analyst | Protocol Architect / Final Acceptance | `Verified` requires implementation, tests, security, and platform evidence |
| `docs/AI_AGENT_*.md`, `AI_TEAM_STATUS.json` | Agent 00 / Documentation Engineer | Architecture Guardian | Preserve role and handoff history |
| `docs/PROTECTED_IPTV_CORE.md` | Architecture Guardian / Protocol Architect | Security Engineer | Protected-core changes require regression evidence |
| `docs/AGENT_DECISIONS.md` | Flutter Architect / Dependency Agent | Architecture Guardian | Decisions are append-only or amended with traceable ADR updates |
| `docs/DEPENDENCIES.md` | Dependency Research Agent | Security Engineer / Platform Engineer | Include version, compatibility, license, maintenance, native implications |
| `docs/PLAYBACK_BACKEND_DECISION.md` | Media Playback Engineer | Platform Engineer / Architecture Guardian | High-risk decision; no popularity-only selection |
| `docs/SECURITY.md` | Security Engineer | Architecture Guardian | Do not suppress findings without documented justification |
| `README.md` | Documentation Engineer | Agent 00 | Must match executable reality and current verified status |
| `.github/workflows/` | DevOps Engineer | Security Engineer / Release Engineer | Review permissions, secrets, runners, artifacts, and failure paths |
| `docs/evidence/` | QA/Test Engineer / Automation Agent | Agent 00 | Milestone evidence is not silently rewritten; manifest every major file |
