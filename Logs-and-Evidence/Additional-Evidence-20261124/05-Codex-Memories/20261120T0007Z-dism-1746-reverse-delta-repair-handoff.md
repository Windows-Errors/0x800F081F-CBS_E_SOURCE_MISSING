# DISM .1746 reverse-delta repair handoff

scope: DISM .1746 reverse-delta repair handoff
started_at: 2026-11-20T00:08:05.361Z
cwd: C:\
session_id: 01a1f612-4213-7fe0-bf85-ee65d51320d7
transcript: C:\Users\Owner\.codex\sessions\2026\11\19\rollout-2026-11-19T15-09-14-01a1f612-4213-7fe0-bf85-ee65d51320d7.jsonl
status: closed
targets:
  - C:\Windows\WinSxS\*26100.1746*\r\
  - G:\Cumulative-Baseline-26340-Insider-2026-11-19\37-* through 44-*
  - C:\Windows\Logs\CBS\CBS.log
constraints:
  - Do not reboot, ResetBase, remove packages, edit registry, or replace live files.
  - Do not reuse the ISO, assembled .9767 r streams, or .1746 f streams as a repair source.
  - Keep the other Codex session uninterruptible.
done_definition:
  - Record verified .9750/.1746 state and failed source tests.
  - Record the exact missing source and controlled next verification.

## evidence

### 2026-11-20T00:08:16.631Z
Fresh direct ScanHealth after the source tests reports image 10.0.26340.10013 repairable, numCorruptions=3, all CSI payload corruption, Total Repaired Corruption=0. CBS names r\\MicrosoftEdgeDevTools.exe, r\\DesktopTargetCompDB_Conditions.xml, and r\\DesktopTargetCompDB_FOD_Metadata_Neutral.xml. The final source test log is G:\\Cumulative-Baseline-26340-Insider-2026-11-19\\35-restorehealth-online-post-reboot\\dism-restorehealth-online-20261119-151747.log; it returned 0x800F0915 CBS_E_REPAIR_CONTENT_MISSING.

### 2026-11-20T00:08:41.896Z
Official KB5122055 PSF/CIX supplies .1746 f\\ streams for all three affected components. The available CIX has no corresponding .1746 r\\ reverse-delta entries. The repair-source-1746 r\\ copies hash identically to the live files and are not replacement payloads.

### 2026-11-20T00:08:48.049Z
Package state remains .10013 rollup and FOD metadata Installed, .1746 baseline rollup and FOD metadata Staged. CheckHealth still says the component store is repairable. No CBS or Windows Update reboot-pending keys and no WinSxS pending.xml are present.
## changes

### 2026-11-20T00:08:54.783Z
No repair was committed. The other Codex session performed controlled RestoreHealth and Add-Package source tests, then read-only archive and hash inspection. No reboot, ResetBase, package removal, registry edit, or direct live-file replacement was performed.

### 2026-11-20T00:45:43.001Z
Session closed on user instruction. Shopify was out of scope. Executed the handoff source audit and post-reboot verification. Searched H:\_working\WindowsUpdate, the G:\Cumulative-Baseline-26340-Insider-2026-11-19 workbench, C:\Windows\SoftwareDistribution, and the mounted E:\ ISO for the exact three 26100.1746 r\ payloads. Only old repair-source-1746 copies were found; their hashes match the live files and they are not replacement content. The KB5122055 update container/PSF provides only .1746 f\ streams. The prior KB5127842 nested-WIM process repaired and committed the .9750/.10013 metadata transition, but did not repair these .1746 reverse-delta payloads. No reboot, ResetBase, package removal, registry edit, direct live-file replacement, or C:\ scratch folder was used. All new evidence stayed under G:\.
## verification

### 2026-11-20T00:09:01.111Z
Verified from CBS.log and the final DISM log: RestoreHealth reached 100 percent and returned 0x800F0915; CSI payload repaired count is 0; RepairNeeded remains yes. Get-MountedWimInfo is empty after cleanup, DISM has exited, and no reboot-pending markers or WinSxS pending.xml exist.

### 2026-11-20T00:45:43.052Z
Final direct DISM checks after reboot: CheckHealth exit 0 reports the component store is repairable; fresh ScanHealth exit 0 reports exactly three CSI payload corruptions and zero repaired: r\MicrosoftEdgeDevTools.exe, r\DesktopTargetCompDB_Conditions.xml, and r\DesktopTargetCompDB_FOD_Metadata_Neutral.xml. Image is 10.0.26340.10013. Package inventory shows 26100.10013 rollup/FOD metadata Installed and 26100.1746 rollup/FOD metadata Staged. Get-MountedWimInfo reports no mounted images. No pending.xml or reboot.xml is present. The f-only RestoreHealth test returned 0x800F0915 (CBS_E_REPAIR_CONTENT_MISSING); the Add-Package restage was not applicable (0xC1900401) and committed nothing.
## rollback

### 2026-11-20T00:09:07.358Z
No live state change was intentionally retained by this audit. Existing evidence and source-test logs are preserved under G:\\Cumulative-Baseline-26340-Insider-2026-11-19\\37-* through 44-*; do not delete them before the next source-validation attempt.
## unresolved

### 2026-11-20T00:09:13.867Z
The exact Microsoft-serviced .1746 r\\ reverse-delta payloads are unavailable. The final ScanHealth identifies three residual payloads, including MicrosoftEdgeDevTools.exe plus the two DesktopTargetCompDB files. KB5122055 provides only f\\ streams, which CBS rejects as replacement content. The component store remains repairable.

### 2026-11-20T00:45:43.104Z
The session did not repair the three .1746 r\ payloads because no exact Microsoft-serviced source/container was located. Do not treat the ISO, assembled .9767 source, .1746 f\ PSF outputs, or hash-identical repair-source-1746 copies as valid replacement sources.
## next_step
- Read the relevant prior note before broad discovery.

### 2026-11-20T00:09:20.982Z
Obtain a Microsoft-serviced source/container carrying all three exact .1746 r\\ payloads. Validate source layout and hashes against CBS identity, then run one controlled RestoreHealth and a fresh ScanHealth. Until that source exists, do not repeat the ISO, assembled .9767 source, .1746 f\\ source, StartComponentCleanup, ResetBase, reboot, package removal, or direct file replacement.

### 2026-11-20T00:45:43.151Z
On resume, read this closed handoff and the 20261120T0031Z-dism-1746-handoff-execution note first. Obtain a Microsoft-serviced source carrying all three exact .1746 r\ payloads; validate source layout, PA31 headers, sizes, hashes, and CBS identity. Then run one controlled /Online /Cleanup-Image /RestoreHealth and one fresh /ScanHealth. Until that source exists, do not repeat the prior source tests or perform reboot, ResetBase, package removal, registry edits, or live-file replacement.
## closeout
closed_at: 2026-11-20T00:09:32.888Z
outcome: partial
next_step: Obtain and hash-validate a Microsoft-serviced source containing all three .1746 r\\ payloads, then run one controlled RestoreHealth followed by fresh ScanHealth; read this handoff before any action.
