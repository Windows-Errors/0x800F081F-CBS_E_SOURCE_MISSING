# Evidence ledger

> Submission appendix: retain the useful system and workbench paths so claims can be followed. The compact bundle omits the large raw evidence archive, expiring signed URLs, and credentials.

This ledger maps reusable claims to preserved evidence. Exact system and workbench paths are retained for auditability and support follow-up. Do not include credentials or expiring signed download URLs. Timestamps are local/system time unless specifically marked as a transcript timestamp. Several records are summaries of direct transcript/artifact review, not a complete row-by-row catalog of the 3,355-file archive.

| ID | Claim | Primary evidence | Confidence | Limits / supersession |
|---|---|---|---|---|
| INV-01 | Current dossier contains 3,355 files, 341 directories, 35,661,574,122 bytes. | Recursive inventory collected 2026-11-24. | Observed | Snapshot can change; record date with future counts. |
| INV-02 | Original collection metadata lists 1,218 files and 3,655,054,266 bytes. | `00-summary/collection-metadata.txt` in dossier. | Observed | Stale/incomplete relative to current tree; do not use as full current inventory. |
| INV-03 | The 1,215 hash manifest rows use literal backtick-`t` delimiters; all listed paths existed in the original dossier on 2026-11-24 and their lengths matched, with no duplicate paths. The manifest omits 2,140 files in the current 3,355-file snapshot. | `07-hashes/SHA256SUMS.tsv`, `07-hashes/SHA256SUMS.csv`, [historical hash script](../SCRIPTS/Historical-Scripts/hash-feedback-dossier.ps1) (originally `00-summary/hash-feedback-dossier.ps1`); manual field parsing/path/length comparison on 2026-11-24. | Observed | The hash script uses a single-quoted formatting string, so the backtick-t sequences were written literally. SHA-256 values were not recomputed; presence/length reconciliation is not an integrity check. |
| OS-01 | Baseline was 26340.9767 / underlying 26100.9767; target was 26340.10013 / underlying 26100.10013. | Case timeline, OS state captures, update package/event records. | Observed | Reconfirm on each new machine; Insider builds and package availability change. |
| CBS-01 | KB5132193 initially failed `0x800F0831` before SetupHost/profile migration; CBS named four direct Host-FOD `.9750` MUM identities. | `01-servicing-logs/workbench-logs/add-target-msu-online.log:2549-2563` shows the four identities and failure; `.../add-target-msu-online.log:5602-5614` gives terminal failure and `Reboot required=no`. `CBS/CbsPersist_20261119132349.log:54-61` and `5446-5450` show missing manifests. Log timestamps span 2026-11-18 23:13-23:20 and 2026-11-19 00:56 (timezone not stated). | Observed | DISM additionally mentions a Host-Opt `.9750` source key, but the four CBS missing-manifest records are Host-FOD. Do not merge these. |
| SRC-01 | Standalone LOF/FOD repository candidates were `.1`/`.6`, not the four direct `.9750` identities CBS requested. | FOD repository inspection/source-test evidence and transcript. | Observed | Do not infer every package in the repository had only these versions. |
| NEST-00 | Online Add-Package of full KB5127842 did not install the missing identities: DPX `0xCA00A005`, four CBS `ERROR_FILE_NOT_FOUND` opens, UpdateAgent `0xC1900401`, then `Nothing to download and install`, reboot=no. | `01-servicing-logs/workbench-logs/KB5127842-online-20261119-1244.log:59,2506-2520,5066-5127`. | Observed | Do not infer success from DISM final wording; no package/reboot effect was established. |
| NEST-01 | KB5127842 is the 26340.9750 amd64 checkpoint. Preserved MSU size is 4,932,355,196 and SHA-1 `E0BCFBCF03D24E5A757917BC3187C65309939BA2`, matching the UUP metadata; internal WIM is 130,612,662 bytes / SHA-256 `2606E4603C96A038477B3377A9F949D4C7DCA07465407A5C1ABE6CE1CE059340`. | Dossier `00-summary/active-session-note.md`; recalculated hash of archived `WindowsUpdate/UUP-26340.10013-EnterpriseClientSync/Windows11.0-KB5127842-x64.clean.msu`; `07-hashes/SHA256SUMS.csv`; transcript ordinals ~11372-11644. | Observed | UUP API entry lacks SHA-256 and size values; outer MSU is not in original SHA256 manifest. Sizes/hashes identify these copies, not universal requirements. |
| NEST-02 | The internal WIM contained all four direct Host-FOD `.9750` MUMs and no matching direct FOD CATs at those searched paths; it also contained signed Host-Opt `.9750` MUM/CAT. | `7z l -slt` output and transcript in the same session range; `00-summary/previous-profile-monitor-note.md` section `online_only_constraint_and_followup_20261119`. | Observed | Absence applies to the searched direct FOD paths, not every package/source. Host-Opt is a separate package and its Add-Package attempt was superseded. |
| NEST-03 | Four extracted MUM SHA-256 values matched corresponding staged package-store files; checkpoint MSU SHA-1 matched captured UUP metadata. | Hash output and source/destination equality checks in transcript; captured UUP metadata. | Observed | The checkpoint source and all four exact files were matched through captured UUP metadata and source/destination hashes. |
| PRIV-01 | Admin and PsExec SYSTEM copy failed Access Denied; temporary helper used live TrustedInstaller token and Robocopy; destination hashes then matched. | Transcript in the nested extraction/staging range; read-only audited original workstation path `C:\Temp\ti-copy-ecs9750.ps1`; [archived source](../SCRIPTS/Historical-Scripts/ti-copy-ecs9750.ps1) and [recovered result](../SCRIPTS/Historical-Results/ti-copy-result.txt). The result records a process-information exception; the destination hash comparison is the separate evidence of the copy outcome. | Observed | High privilege and machine-specific. Do not operationalize as default procedure. |
| LCU-01 | `dism.exe /English /Online /Add-Package ... /NoRestart` on KB5132193 returned exit 0 after ~257 sec and requested restart. | Transcript; `add-target-msu-online-after-9750-metadata.log`. | Observed | Staging is not commit; log/exit code alone do not prove post-boot state. |
| LCU-02 | After user-authorized reboot, build advanced to/committed as 26340.10013. | Post-reboot build and package/event captures in `10-postrestart-verification` onward; follow-up notes. | Observed | Separate from clean component-store health. |
| HEALTH-INTERIM-01 | On Nov 19 at 12:27 and 12:29, archived post-restart DISM ScanHealth outputs said “The component store is repairable”; `sfc /verifyonly` said Windows Resource Protection found no integrity violations. | `10-postrestart-verification/dism-scanhealth-20261119-2027.log.stdout` (final lines); `dism-scanhealth-20261119-2029.stdout.txt` (final lines); `sfc-verifyonly-20261119-2027.txt` (UTF-16 output). | Observed | These checks preceded the later exact `.1746` corruption enumeration and do not supersede DISM as the component-store result. They are not the Nov 20 final clean DISM/SFC probe. |
| DISM-INTERIM-01 | The post-boot probe counted six corruptions: four `.9750` Host-FOD catalog/manifest records and two `.1746` CSI payload corruptions; zero repaired; SFC verify-only passed. | `20261119T1524Z-dism-post-reboot-verification.md`; its associated transcript. | Observed | H: ScanHealth outputs show repairable state but do not list this count. A later source-hunt scan still counted six; later direct scans counted two then three CSI payloads only. No cause for the changing count is established. |
| DISM-01 | Post-source-hunt direct ScanHealth first recorded two `.1746` CSI `r\` DesktopTargetCompDB files; a later fresh scan recorded three, adding `MicrosoftEdgeDevTools.exe`; both reported zero repaired. | G: direct-scan log `34-direct-scanhealth-post-reboot/dism-scanhealth-direct-20261119-151344.log` / live CBS capture (session transcript ordinal ~235); `20261120T0007Z-dism-1746-reverse-delta-repair-handoff.md` at 00:08Z and associated transcript. | Observed across separate captures | These follow-up records are outside H:. Counts differ from the earlier six-record probe; the change is unexplained. Nov 20 final clean DISM/SFC supersedes these as current state. |
| DISM-02 | Tested ISO, reverse-delta assembly and KB5122055 source paths returned `0x800F0915` or lacked exact `r\` streams. | `10`-`16` source hunt logs and transcript records. | Observed | Do not claim those are the only possible sources. Repeat only with materially new evidence. |
| SETUP-01 | Nov 20 Settings Recovery “Fix problems using Windows Update” rolled back at First Boot > Migrate Data with `0x800707E7 / 0x3000D`; Setup requested `Owner`, allocated `Owner.000`, and named two cache database paths. | Live `C:\$WINDOWS.~BT\Sources\Panther\setupact.log:4701011-4701036,4701085-4701103`; `C:\$WINDOWS.~BT\Sources\Panther\diagerr.xml:2266-2274`; `C:\$WINDOWS.~BT\Sources\Rollback\setupact.log:44921-44923,45050-45063,45203-45209`; Nov 20 probe note `20261120T0941Z-windows-update-repair-rollback-probe.md`. | Observed | These live Nov 20 logs are outside the archived H: dossier. Collision trigger remains unresolved; this is distinct from CBS `0x800F0831`. |
| SETUP-ARCHIVE-01 | Archived H: Panther logs record a separate Nov 6 rollback with `0x800707E7` and an Owner/Owner.000 suffix mismatch. | `03-panther-setup-logs/Windows-Panther/NewOs/Panther/setupact.log:3403898-3403913,3403962-3403971`; `.../diagwrn.xml:7467`; `.../Rollback/setupact.log:45449-45463`. | Observed | Same failure signature does not prove the Nov 6 and Nov 20 attempts shared a trigger; do not cite these archived files as the Nov 20 attempt. |
| CACHE-01 | Cache batch run at 2026-11-20 04:51:16 reported `query.exe : No User exists for Owner`; strict PowerShell error stopped payload before deletion. | `C:\Users\DavidAdmin\OwnerProfileRepair.log` and `.bat`; read-only code/log inspection. | Observed | Scheduled-task self-deletion succeeded, but did not mean cache deletion succeeded. |
| CACHE-02 | `cversions.3.db` and the cited versioned GUID DB were timestamped 06:29:49, before Event 19 success at 06:33:54. | Live file metadata capture, Event 19, planned restart 06:30:39. | Observed | Point-in-time evidence. The folder later changed; do not present today's contents as Nov 20 state. |
| WU-01 | Windows Update Feature Update 26340.10013 succeeded at 06:33:54; restart planned 06:30:39; boot at 06:31:38. | Live `System.evtx`: Event 19, provider `Microsoft-Windows-WindowsUpdateClient`, RecordId 503; Event 1074, provider `User32`, RecordId 305; Kernel-General Event 12, RecordId 320. Nov 20 verification transcript corroborates. | Observed | Local machine time; same numeric build refresh, not an increase beyond 26340.10013. These Nov 20 events are outside H: `06-event-logs`. |
| SETUP-02 | Successful run completed OOBE/UpgradeComplete and moved `$WINDOWS.~BT`; no live Owner.000 mismatch remained. | `C:\Windows\Panther\UnattendGC\setupact.log:745-766`; post-success profile probe. | Observed | Confirms successful completion; the live C: evidence is outside the H: archive. |
| HEALTH-01 | Final probe: 103 installed, 87 staged, 86 superseded, zero pending; DISM CheckHealth/ScanHealth clean (`numCorruptions=0`); SFC verify clean. | `20261120T1658Z-windows-update-dism-success-deep-probe.md`; live DISM/CBS; Setup Event 1014, provider `Microsoft-Windows-Servicing`, RecordId 6 at 08:45:57; associated Nov 20 session transcript. | Observed | Local machine time; counts are a point-in-time inventory. Final live evidence is outside H:. Do not treat these as expected values on another OS. |
| CAUSAL-01 | Cache deletion did not cause the successful update. | Cache batch exited before deletion; named files still existed before success. | Strongly supported | Evidence excludes the proposed purge as the mechanism; the cause of later success remains unresolved. |
| CAUSAL-02 | The nested `.9750` MUM discovery/staging directly unblocked the original KB5132193 failure: the target staged successfully afterward and committed on reboot. The broader recovery sequence culminated in a later successful Windows Update refresh and clean health checks. | CBS identity/error, exact MUM discovery/staging and target retry; reboot commit; separate final WU success timeline and final DISM/SFC records. | Strongly supported for original blocker and end-to-end recovery | The exact later operation that cleared residual `.1746` corruption is not isolated; do not conflate it with the MUM staging step. |

## Artifact-location key

- `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\00-summary\`: original executive summary, timeline, collection metadata and scripts.
- `...\01-servicing-logs\`: CBS/DISM servicing evidence.
- `...\02-windows-update-logs\`: Windows Update trace/log captures.
- `...\03-panther-setup-logs\`: Setup/Panther migration/recovery evidence.
- `...\04-package-evidence\`: package, repository and servicing identity evidence.
- `...\10-postrestart-verification\` through `...\16-post-source-hunt-scanhealth\`: post-reboot verification and source-hunt branches.
- `H:\_working\WindowsUpdate\...`: nested source extraction, target MSU and DISM log outside the dossier.
- `C:\Users\Owner\.codex\sessions\2026\11\18\rollout-2026-11-18T18-17-07-01a1f197-ec0d-7930-b694-b7aac6f05b1c.jsonl`: main nested extraction and target retry transcript.
- `C:\Users\Owner\.codex\sessions\2026\11\20\rollout-2026-11-20T08-39-04-01a1f9d3-6a99-7a90-9782-0ee8602878c3.jsonl`: final verification probe transcript.
- `C:\Users\Owner\.codex\memories\extensions\ad_hoc\notes\20261124T1110Z-windows-update-enterpriseclientsync-dossier-inventory-plan.md`: continuity checkpoint with command and chronology details.

## Remaining evidence work

Before calling this publication-ready, reconcile exact raw log filenames/line ranges for the initial CBS failure, `.1746` records, Setup rollback, and final Panther success. Recompute hashes for a deliberately selected critical subset (outer MSUs, nested WIM, MUMX ESD/collection, four MUMs, and matching staged files) and record source/output equality. The stored 1,215 digests were not globally recalculated; preserve all files and do not deduplicate.




















