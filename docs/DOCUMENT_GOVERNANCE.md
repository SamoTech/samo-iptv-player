# Document Governance

## Purpose

Project documentation is part of the engineering control plane. Historical evidence, status, parity, architecture, dependency, security, and release claims must remain traceable to commits and must never be rewritten to hide a regression or make a milestone appear complete.

## Rules

1. Existing evidence is append-only in practice: corrections use an addendum or a new milestone file.
2. Status changes require executable evidence, a test/build/security result, and a commit reference.
3. Historical blockers remain visible until their resolution is evidenced.
4. The README may evolve continuously but must not contradict migration status or parity evidence.
5. Protected documents require review by the orchestrator and Architecture Guardian before commit.
6. Milestone evidence is stored in `docs/evidence/` and indexed by `EVIDENCE_MANIFEST.json`.
7. A report must distinguish implementation, verification, platform support, release, and publication.
8. The original Python repository and prior audit documents remain the behavioral source of truth until the parity gate passes.

## Correction policy

If an evidence file is factually wrong, do not rewrite it in place. Create a correction file named `<original>_ADDENDUM.txt` or append a clearly dated correction section, update the manifest, and record the correcting commit. This preserves the historical audit trail.

## Review sequence

For meaningful milestones: inspect source and original behavior, implement, run tests and relevant security/build checks, review the protected core, update status/Todo/parity/README/handoff, update evidence, commit, push, fetch origin, verify `HEAD == origin/main`, and only then report completion.
