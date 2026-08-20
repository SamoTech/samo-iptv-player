# Wave 7 Baseline Inspection

**Inspection date:** 2026-08-20

**Repository:** `SamoTech/samo-iptv-player`

## Baseline

The repository working tree was clean at the start of Wave 7. `main` and `origin/main` point to `f7d6d0b`, the Wave 6 final audit publication commit. Wave 6 is documented as complete for the available environment but not complete at final acceptance.

The current verified baseline is 135 passing Flutter tests, analyzer pass, Web and Linux release builds, local security/artifact validation, hosted Flutter CI/Security/Build Matrix success, Vercel source/build validation, Linux synthetic Xtream → MPEG-TS → media_kit/libmpv → H.264 → decoded video, and a separate Web HLS baseline. No Wave 7-specific Todo or evidence files existed before this continuation.

The protected migration-level report `docs/FINAL_AUDIT_REPORT.md` exists and had SHA-256 `4669a77aed5e4d69faae754f1599327c0eeac5f47fc8b9205776b453d33d26a5`. It must remain unmodified until migration-level final acceptance.

The repository contains Android/iOS/macOS/Windows/Linux/Web scaffolding and existing Flutter CI, Security, Build Matrix, Release, and Vercel workflows. Hosted build workflows are not treated as device runtime evidence.

## Wave 7 boundary

The Wave 7 mission is first real IPTV acceptance through the real application UI. The existing Linux synthetic Xtream/MPEG-TS result is a regression baseline only. The next meaningful result must be materially different: real target video plus observable audio from a real or authorized IPTV source. No additional architecture, models, abstractions, synthetic fixture, proxy, relay, or speculative codec implementation is justified before a real runtime test proves a gap.
