# Evidence index for Microsoft/Feedback Hub submission

The full dossier is `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19` (3,355 files, 35,661,574,122 bytes). Do not upload the full dossier. This index lists the high-value evidence and full local paths so selected small logs/excerpts can be attached if requested.

## Recovered investigation scripts

- [Script inventory and historical provenance](../SCRIPTS/README.md) — recovered original collection, hashing, monitoring, and case-specific helper sources.
- [Historical result files](../SCRIPTS/Historical-Results/) — supplied by the original investigator during repository consolidation, not newly collected during the incident. The copy result's exception is not an independent confirmation of the copy outcome.

## Primary failure and missing identities

- Initial target Add-Package log: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\workbench-logs\add-target-msu-online.log`.
  - CBS missing four Host-FOD `.9750` identities: lines 2549-2563.
  - Terminal failure / reboot=no: lines 5602-5614.
- CBS persistent log: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\CBS\CbsPersist_20261119132349.log`.
  - Missing-manifest records: lines 54-61 and 5446-5450.
- Full checkpoint MSU attempt that did not resolve them: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\workbench-logs\KB5127842-online-20261119-1244.log`.
  - DPX `0xCA00A005`: line 59.
  - CBS missing-file opens: lines 2506-2520.
  - UpdateAgent `0xC1900401`: lines 5066-5096.
  - “Nothing to download and install” and reboot=no: lines 5123-5127.

## Nested source and successful target transaction

- Checkpoint MSU: `H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5127842-x64.clean.msu`.
  - 4,932,355,196 bytes; SHA-1 `E0BCFBCF03D24E5A757917BC3187C65309939BA2` matched captured UUP metadata.
- Internal WIM: `Windows11.0-KB5127842-x64.wim` extracted from the checkpoint MSU.
  - 130,612,662 bytes; SHA-256 `2606E4603C96A038477B3377A9F949D4C7DCA07465407A5C1ABE6CE1CE059340`.
- Four `.9750` MUMs: hashes and architecture/language mapping are in `../docs/nested-package-walkthrough.md`.
- Source/destination file equality and successful retry: transcript `C:\Users\Owner\.codex\sessions\2026\11\18\rollout-2026-11-18T18-17-07-01a1f197-ec0d-7930-b694-b7aac6f05b1c.jsonl`, ordinals approximately 11372-11644.
- Successful target Add-Package log: `H:\_working\WindowsUpdate\add-target-msu-online-after-9750-metadata.log`.
  - Exact command, exit 0, duration about 257 seconds, and reboot-required status are recorded in `../docs/nested-package-walkthrough.md`.
- Target MSU: `H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5132193-x64.msu`.
  - 4,878,567,815 bytes; SHA-1 `04661C81D3CB2F2D0EA64A91B7C6C712446858C3`.

## DISM source-hunt records

- H: archived source attempts: folders `11-restorehealth-E-postrestart` through `16-post-source-hunt-scanhealth` under `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\workbench-logs`.
  - Per-run source, error, reboot status, and log lines are in `../docs/branch-map.md`.
- G: later `.1746` source-hunt: `G:\Cumulative-Baseline-26340-Insider-2026-11-19`.
  - `35-restorehealth-online-post-reboot\dism-restorehealth-online-20261119-151747.log:272-280` ends `0x800F0915`.
  - `37-kb5122055-expanded-source` through `44-scanhealth-after-kb5122055-restage` record the additional source and ScanHealth attempts.
  - Exact three residual `.1746` resources and the missing `r\` streams are documented in `../docs/AI-to-AI-technical-directive.md` and `../docs/incident-reconstruction.md`.

## Final success outside the H: archive

- WindowsUpdateClient Event 19, RecordId 503: Feature Update `26340.10013` successful at 2026-11-20 06:33:54 system time.
- User32 Event 1074, RecordId 305: planned restart at 06:30:39.
- Kernel-General Event 12, RecordId 320: boot at 06:31:38.
- Setup Event 1014, RecordId 6: zero corruption found/repaired at 08:45:57.
- Panther migration completion: `C:\Windows\Panther\UnattendGC\setupact.log:745-766`.
- Separate Settings Recovery rollback evidence: `C:\$WINDOWS.~BT\Sources\Panther\setupact.log:4701011-4701036,4701085-4701103`; this is not the successful WU transaction.
- Final verification transcript: `C:\Users\Owner\.codex\sessions\2026\11\20\rollout-2026-11-20T08-39-04-01a1f9d3-6a99-7a90-9782-0ee8602878c3.jsonl`.

## Large payload policy

The documentation package contains paths, sizes, hashes, selected log locations, and reproducible inspection commands. It does not contain the 4.93 GB checkpoint MSU, the 4.88 GB target MSU, extracted WIM payloads, or the 35.66 GB dossier. Provide an individual payload only if Microsoft requests that exact artifact through an approved channel.
