# Evidence-based incident reconstruction

> Technical incident record: useful system and workbench paths are retained for auditability and support follow-up. The compact bundle excludes the 35.66 GB archive and expiring signed URLs/credentials.

## The story behind the failure

For months, Windows Update would not apply the cumulative updates reliably. Feature updates were forced through as workarounds while cumulative updates were skipped. Work Folders was removed during the troubleshooting history, but the servicing failure persisted. Some updates could appear to install while DISM continued to report a repairable component store. The hidden CBS dependency was not identified until the package hunt exposed the exact missing `.9750` Host-FOD manifests.

## Scope and machine context

Case folder: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19`.

Inventory at 2026-11-24: 3,355 files, 341 directories, 35,661,574,122 bytes (33.22 GiB / 35.66 decimal GB). The original `00-summary/collection-metadata.txt` describes 1,218 files and 3,655,054,266 bytes, so it predates a large amount of later evidence and payload material. Preserve this discrepancy in any archive manifest.

The affected OS baseline was build 26340.9767, with underlying servicing build 26100.9767. The target update was KB5132193 to build 26340.10013 / underlying 26100.10013. The relevant component family was EnterpriseClientSync Host FOD. Exact OS edition, architecture, languages, package names, and build must be re-confirmed on any new machine; do not transplant this incident's package files.

## State timeline

| Local date/time (2026-11) | Phase | Observed action/result | What it proves |
|---|---|---|---|
| Nov 18 23:13-23:20 through Nov 19 00:56 (system-log timestamps; timezone not stated) | Baseline failure | KB5132193 attempt failed `0x800F0831`; CBS logged four missing direct Host-FOD `.9750` MUM identities. | The first blocker was package metadata resolution, before the later profile migration issue. |
| Nov 19, morning | Source/container experiments | Online Add-Package of the full KB5127842 checkpoint MSU did not install the four missing identities: DPX `0xCA00A005`, CBS `ERROR_FILE_NOT_FOUND` for all four Host-FOD `.9750` MUMs, UpdateAgent `0xC1900401`; DISM ended with “Nothing to download and install” and reboot=no. MUMX source-layout variants and exported FOD/Add-Capability trials also did not satisfy the dependency. The offline/WinRE route was considered and declined to keep Codex available. | The full checkpoint apply and repository-layout trials did not repair the direct metadata lookup. User availability ruled out offline servicing at that stage. |
| Nov 19, afternoon | Nested source recovery | The KB5127842 26340.9750 checkpoint MSU (4,932,355,196 bytes; SHA-1 matched the captured UUP metadata) was inspected; its 130,612,662-byte internal WIM contained all four direct `.9750` MUMs. Each extracted MUM SHA-256 matched its corresponding package-store copy. | The exact four files CBS had requested were located and matched through the captured source metadata and source/destination hashes. |
| Nov 19, after metadata staging | Target LCU stage | DISM `/Online /Add-Package /NoRestart` against KB5132193 returned exit 0, took about 257 seconds, and indicated restart required. | LCU staged successfully; commit still depended on reboot. |
| Nov 19, after user-authorized reboot | Commit and health check | KB5132193 committed to 26340.10013. A post-boot probe recorded six ScanHealth corruptions: four `.9750` Host-FOD catalog/manifest records and two `.1746` CSI payloads; zero repaired. SFC `/verifyonly` found no integrity violations. The two H: ScanHealth outputs at 12:27 and 12:29 also said “The component store is repairable.” | Update commit and component-store health were separate outcomes; SFC clean did not override DISM repairable. |
| Nov 19, post-reboot source hunt | RestoreHealth branch | The ISO, assembled reverse-delta, FOD repository, and KB5122055 source attempts returned `0x800F0915` or lacked matching `r\` streams; the later fresh scan still reported three CSI payload corruptions and zero repaired. | Those tested sources did not repair the three remaining records. |
| Nov 20, separate attempt | Settings Recovery reinstall | Live `$WINDOWS.~BT` Setup logs outside this H: archive show “Fix problems using Windows Update” rolled back in First Boot > Migrate Data with `0x800707E7 / 0x3000D`; Setup requested `Owner`, allocated `Owner.000`, and named two cache database paths. | This was a separate migration-phase problem, not the original CBS missing-package error. |
| Nov 20 04:51:16 system time | Cache batch | `query.exe user Owner` reported “No User exists for Owner”; PowerShell stop-on-error exited before payload deletion. Scheduled-task self-deletion succeeded. | The cache deletion did not occur. |
| Nov 20 06:30:39-06:33:54 system time | Successful WU refresh | System Event 1074 RecordId 305 planned the restart at 06:30:39; Kernel-General Event 12 RecordId 320 recorded boot at 06:31:38; WindowsUpdateClient Event 19 RecordId 503 recorded success at 06:33:54 for Feature Update 26340.10013. | Windows Update completed the later Feature Update refresh to the same numeric build. The separate cache-purge log shows the batch stopped before deleting anything, so cache deletion was not the fix. |
| Nov 20 post-success probe | Final validation | Live Panther `UnattendGC/setupact.log:745-766` recorded UpgradeComplete/OOBE completion; package state had no pending packages; DISM CheckHealth/ScanHealth and SFC verify were clean. Setup Event 1014 RecordId 6 at 08:45:57 reported zero corruption found and repaired. | Final inspected machine state was healthy after the successful WU refresh. |

## ScanHealth progression and unresolved count change

| Capture | Observed result | Evidence boundary |
|---|---|---|
| Nov 19 post-boot probe, verified 15:41Z | Six corruptions: four `.9750` Host-FOD catalog/manifest records plus two `.1746` CSI payloads. `Total Repaired Corruption: 0`; SFC verify-only passed. | Follow-up note `20261119T1524Z-dism-post-reboot-verification.md`; this count is not present in the H: stdout capture. |
| Nov 19, 12:27 and 12:29 local H: outputs | Both DISM ScanHealth runs say the component store is repairable; the paired SFC output says no integrity violations. | `10-postrestart-verification`; these outputs do not enumerate corruption count or identities. |
| Nov 19 source-hunt checkpoint, 21:51Z handoff | Final ScanHealth still counted six: four `.9750` Host-FOD catalog records and two `.1746` CSI payloads; zero repaired. | `20261119T2151Z-dism-source-hunt-final.md`; H: `16-post-source-hunt-scanhealth` log path recorded in the note. |
| Later direct source-hunt scan | Two `.1746` `r\` CSI payloads: `DesktopTargetCompDB_Conditions.xml` and `DesktopTargetCompDB_FOD_Metadata_Neutral.xml`; zero repaired. | G: workbench direct ScanHealth log and live CBS capture. |
| Fresh scan after further source tests, Nov 20 handoff at 00:08Z | Three `.1746` CSI payloads: the two DesktopTargetCompDB files plus `MicrosoftEdgeDevTools.exe`; zero repaired. | `20261120T0007Z-dism-1746-reverse-delta-repair-handoff.md` and associated transcript. |
| Nov 20 after separate WU refresh | DISM CheckHealth/ScanHealth clean, `numCorruptions=0`; SFC verify-only clean. | `20261120T1658Z-windows-update-dism-success-deep-probe.md` and its transcript. |

The count and corruption classes changed across captures: six records in the first post-boot probe, two and then three `.1746` CSI payload records in later source-hunt scans, and zero in the final Nov 20 health probe. The package hunt and exact MUM staging directly broke the original CBS/KB5132193 dependency deadlock, as shown by successful target staging and reboot commit. The `.1746` payload findings were a separate layer that remained after that commit; the exact individual operation that cleared those final health records was not isolated in the logs.
## Nested versions and package roles

The most important naming distinction is that similar build numbers identify different package layers and roles. Initial CBS records explicitly flag four direct Host-FOD missing manifests. DISM also logged a Host-Opt `.9750` key as not found in the expanded target MSU source; the preserved CBS missing-manifest corruption records that define the four-MUM recovery set are for Host-FOD. Keep the Host-Opt observation separate unless more evidence establishes its role.

```text
Host OS baseline: 26340.9767  (underlying 26100.9767)
  + KB5132193 target LCU -> 26340.10013 (underlying 26100.10013)

KB5127842 combined checkpoint MSU (named for the .9750 checkpoint)
  `-- internal Windows11.0-KB5127842-x64.wim
       `-- direct EnterpriseClientSync-Host-FOD package metadata at 26100.9750
            |-- amd64 neutral MUM
            |-- amd64 en-US MUM
            |-- wow64 neutral MUM
            `-- wow64 en-US MUM
```

`.9750` is the package metadata build found inside the checkpoint WIM. It is not the target LCU version. KB5127842 served as a verified source container in this investigation; the target update was KB5132193. The `.1`/`.6` standalone FOD CAB content found in the LOF repository did not supply the four direct `.9750` identities CBS requested.

## Causal boundaries

1. **Initial servicing failure:** missing package metadata was reported before SetupHost/profile migration began.
2. **LCU stage/commit:** the LCU stage succeeded after metadata became available; reboot committed it.
3. **Residual `.1746` damage:** post-reboot DISM found three separate CSI reverse-delta file errors. Tested RestoreHealth sources did not repair them.
4. **Profile migration rollback:** later Settings recovery reinstall stopped during Migrate Data with a profile suffix collision. This was not the original `0x800F0831` failure.
5. **Cache script:** run failed before deleting its payload. Named cache files still existed immediately before later success.
6. **Final success:** a subsequent Windows Update feature update refresh succeeded and final health checks were clean.

The H: archive preserves the 11-16 DISM source attempts, repairable-state scan logs, and separate Nov 6 Panther rollback logs. Those Nov 6 Setup records have a similar profile suffix error but are not the Nov 20 Settings Recovery attempt. The Nov 20 rollback is evidenced by live `$WINDOWS.~BT` logs outside H:. The exact two-to-three corruption enumeration and source-level `f\`/`r\` comparison are corroborated by the G: workbench and Nov 20 follow-up handoff/transcript. The sequence shows the complete recovery arc: exact `.9750` metadata discovery and staging unblocked KB5132193, the target LCU committed after reboot, later source hunts isolated separate `.1746` payload damage, and the subsequent Windows Update refresh completed with clean DISM/SFC health. This end-to-end troubleshooting process got Windows Update working again. The failed cache batch played no part because it stopped before deletion; the logs do not isolate which specific later servicing action cleared the final `.1746` records.

## Transcript and artifact anchors

- Exact nested extraction and hash comparison: Codex session transcript `C:\Users\Owner\.codex\sessions\2026\11\18\rollout-2026-11-18T18-17-07-01a1f197-ec0d-7930-b694-b7aac6f05b1c.jsonl`, approximately ordinals 11372-11644, local transcript timestamps Nov 19 afternoon.
- Exact target MSU DISM retry: same transcript, target `H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5132193-x64.msu`, log `H:\_working\WindowsUpdate\add-target-msu-online-after-9750-metadata.log`.
- Final health probe: `C:\Users\Owner\.codex\sessions\2026\11\20\rollout-2026-11-20T08-39-04-01a1f9d3-6a99-7a90-9782-0ee8602878c3.jsonl`; corroborated by `20261120T1658Z-windows-update-dism-success-deep-probe.md` in Codex memory.
- Cache batch run log: `C:\Users\DavidAdmin\OwnerProfileRepair.log`; source batch `C:\Users\DavidAdmin\OwnerProfileRepair.bat`; these identify the historical cache attempt; the compact bundle retains the paths but does not copy the raw batch/run log.

See `evidence-ledger.md` for per-claim provenance and gaps.

















