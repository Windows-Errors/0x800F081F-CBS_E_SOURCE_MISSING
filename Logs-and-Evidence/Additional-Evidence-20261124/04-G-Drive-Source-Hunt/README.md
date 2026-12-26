# Windows 11 26340 Insider cumulative MSU archive

Created 2026-11-19 for the live Windows 11 26H2 Insider line `26340.10013`.

This is a download-only archive. Nothing here is installed or applied. It is deliberately separate from `H:\_inbox\Cumulative-Baseline_BUILD`, whose newest public Catalog payload is the older `26300.9711` generation.

## What this archive contains

- Current amd64/x64 26340 builds returned by the UUP Dump JSON API, refreshed at plan-generation time.
- Every `Windows11.0-KB*-x64.msu` file exposed for each build, deduplicated by SHA-256.
- Microsoft delivery CDN URLs, UUP build UUIDs, sizes, SHA-1/SHA-256 digests, per-file logs, and verification receipts.
- MSUs stored under `MSUs\\<build>\\`; no CAB/ESD/WIM payloads are downloaded by this workflow.

The UUP API is used only to discover the package metadata. Each file is downloaded from the signed Microsoft delivery CDN URL returned by that API and verified against both advertised SHA-1 and SHA-256 before it is renamed from `.partial` to `.msu`.

## Workflow

1. `Prepare-NewGenerationPlan.ps1` refreshes the 26340 build list, queries each amd64 build with rate-limit backoff, caches the raw API responses, and writes `download-plan.json` plus `SOURCE-MANIFEST.json`.
2. `Download-NewGeneration.ps1` downloads two MSUs at a time with curl resume support, preserves partial files, enforces an 8 GiB `G:` reserve, and verifies both hashes.
3. `Build-Manifest-NewGeneration.ps1` writes `MSU-MANIFEST.csv`, `MSU-MANIFEST.json`, and `SHA256SUMS.txt`.
4. `Run-NewGeneration.ps1` runs the complete workflow and records `DOWNLOAD-STATUS.json`.

To resume after interruption, run `Run-NewGeneration.ps1` again. API URLs are signed and temporary; rerunning the preparation step refreshes them before resuming.

Do not feed this entire archive to DISM. Select a build-matched MSU/container and preserve the source/build/hash evidence first.
