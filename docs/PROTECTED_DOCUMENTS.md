# Protected Documents

The following documents are protected control-plane artifacts. They may be updated only with evidence, review, and a traceable commit.

| Protected path | Protection reason |
|---|---|
| `MIGRATION_STATUS.json` | Machine-readable truth about implementation, tests, platform state, blockers, and release status |
| `docs/FLUTTER_MIGRATION_TODO.md` | Dependency graph and ordered execution record |
| `docs/FLUTTER_FEATURE_PARITY_MATRIX.md` | Behavioral parity gate and limitation record |
| `docs/AI_AGENT_TEAM.md` | Team ownership and protected-core responsibilities |
| `docs/AI_AGENT_TASK_BOARD.md` | Active assignments, reviewers, dependencies, and evidence |
| `docs/AI_AGENT_GOVERNANCE.md` | Coordination, review, no-fake, and blocker rules |
| `docs/PROTECTED_IPTV_CORE.md` | Protocol, provider, playback, persistence, and security protected boundaries |
| `docs/AGENT_DECISIONS.md` | Traceable architecture and dependency decisions |
| `docs/AGENT_HANDOFFS.md` | Milestone handoffs and next-dependency records |
| `docs/DEPENDENCIES.md` | Dependency compatibility, licensing, maintenance, and platform evidence |
| `docs/DEPENDENCY_RESEARCH_NOTES.md` | Research source notes used for package decisions |
| `docs/PLAYBACK_BACKEND_DECISION.md` | High-risk playback backend selection and limitations |
| `docs/DOCUMENT_GOVERNANCE.md` | Documentation immutability and correction rules |
| `README.md` | Public project control document and verified product state |
| `docs/evidence/` | Historical milestone outputs and verification logs |

## Enforcement

GitHub review ownership is declared in `.github/CODEOWNERS`. Local work must still follow the governance sequence; CODEOWNERS does not replace tests, security review, architecture review, or evidence manifests.
