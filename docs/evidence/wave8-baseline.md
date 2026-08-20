# Wave 8 Baseline Inspection

**Inspection date:** 2026-08-20

**Repository:** `SamoTech/samo-iptv-player`

## Repository state

The restored Git worktree is clean at Wave 7 final audit commit `506ba97`, with `origin/main` at the same commit. Wave 1–7 implementation and audit history are preserved. The protected `docs/FINAL_AUDIT_REPORT.md` has SHA-256 `4669a77aed5e4d69faae754f1599327c0eeac5f47fc8b9205776b453d33d26a` and is unchanged.

Wave 7 status is `wave7_first_real_iptv_acceptance_pending_external_runtime_provider_audio`. The proven media baseline remains the Linux synthetic Xtream → MPEG-TS → media_kit/libmpv → H.264 → decoded-video path, with 40 decoded frames at 320×180, plus a separate Web HLS baseline. Wave 7 did not obtain Android runtime, an authorized provider, observable audio, real UI playback, complete recovery, subtitle rendering, or profile performance.

The worktree contains Android/iOS/macOS/Windows/Linux/Web Flutter scaffolding, the existing media_kit/libmpv backend, 27 Dart test files representing the existing 135-test suite, CI/Security/Build Matrix/Release/Vercel workflows, Wave 7 evidence, and status/manifests.

## Wave 8 boundary

Wave 8 is intentionally different from prior blocker waves. Before classifying a missing runtime as external, it requires active attempts at all technically legitimate, locally possible, repository-compatible routes: official Android SDK tooling, emulator prerequisites, available virtualization, approved local audio, Firebase Test Lab prerequisites without unauthorized billing/project creation, and authorized self-hosted runner options. If all legitimate enablement attempts fail at a precise external boundary, Wave 8 must stop engineering-only execution rather than generate another repetitive wave.

The final acceptance target remains first real IPTV video plus observable audio through the actual SamoTech IPTV Player UI. The existing Linux synthetic result is regression evidence only.
