# AI Agent Governance

## Authority

Agent 00, the Chief Orchestrator, owns the dependency graph and milestone status. Agent 14, the Architecture Guardian, may reject changes that violate dependency direction, weaken protocol/playback behavior, expose secrets, add fake support, or lack regression evidence. Agent 22 may recommend parity or release completion only after the complete gate evidence exists.

## Coordination protocol

Before modifying protected core, the assigned agent records **TASK, FILES, DEPENDENCIES, and RISK** in the task board or handoff record. Agents must inspect the latest working tree first. Conflicting changes to the same provider adapter, database migration, playback backend, architecture contract, or release workflow are serialized.

## Required task loop

1. Inspect the current source, tests, documentation, and original behavior.
2. Implement the smallest complete change that preserves the contract.
3. Add deterministic synthetic fixtures and focused tests.
4. Run formatting, analyzer, targeted tests, security checks, and relevant builds.
5. Fix failures rather than hiding them.
6. Re-run the full relevant gate.
7. Update Todo, parity, machine status, and handoff evidence.
8. Create one logical commit and push it.
9. Verify the remote commit and CI state before continuing.

## Protected-core review

Protected changes require review of protocol correctness, provider/session isolation, URL construction, logging redaction, persistence boundaries, playback lifecycle, stale-result handling, and claims in documentation. Compilation alone never moves a feature to `VERIFIED`.

## Blocker policy

A normal code, test, dependency, or build failure is not an external blocker. It must be diagnosed and fixed. A genuine external prerequisite—such as a native hosted runner, platform SDK, signing credential, or authorized provider evidence—must be recorded with exact command output, required account/secret/configuration, what is already automated, and how execution resumes once provisioned.

## No-fake policy

Production code must not contain fake provider responses, hardcoded IPTV channels, fake playback, success-returning empty methods, unsupported adapters marked as supported, or placeholder UI that implies completed functionality. Unsupported behavior must remain explicitly pending or deferred.

## Preservation policy

The original Python implementation remains intact until the parity, security, test, platform, and release gates pass. Historical evidence must remain available even after eventual cleanup.
