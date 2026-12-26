# Windows Update and DISM success deep probe - 2026-11-20 16:58Z

## Scope

Fresh read-only verification after the user reported a successful Windows Update and clean DISM. The earlier 09:41Z rollback note was historical context; this run was performed after the successful attempt, with the user later logged on as Owner.

## Verified evidence

- Current OS is Windows 11 Insider Preview build `26340.10013`; current Owner SID still maps to `C:\Users\Owner`; `C:\Users\Owner.000` is absent.
- System WindowsUpdateClient Event 19 at `2026-11-20 06:33:54` reports: `Installation Successful` for `Windows 11 Insider Preview Feature Update (26340.10013)`.
- System Event 1074 at `06:30:39` records a planned OS-upgrade restart; Kernel-General boot events follow at `06:31:38` and the current boot is `07:49:13`.
- `C:\Windows\Panther\UnattendGC\setupact.log` lines 745-766 record the live terminal path: `IMAGE_STATE_UNDEPLOYABLE -> IMAGE_STATE_COMPLETE`, OOBELdr exit `0x0`, post-OOBE command exit `0`, `UpgradeComplete` creation, `$WINDOWS.~BT` moved to `C:\Windows.old\$WINDOWS.~BT` successfully, and WinDeploy exit `0x0`.
- Current `Package_for_RollupFix~...~~26100.10013.1.2` and `Package_for_ServicingStack_10013~...~~26100.10013.1.1` are Installed. `Get-WindowsPackage -Online` reported 103 Installed, 87 Staged, 86 Superseded, and zero Pending packages.
- DISM `/Online /Cleanup-Image /CheckHealth` returned `No component store corruption detected` with exit `0`.
- DISM `/ScanHealth` CBS evidence at `08:45:49` reports `numCorruptions = 0`; processing completed at `08:45:57` with `HRESULT = 0x00000000 - S_OK`. Setup Event 1014 at the same time reports status `0x0`, zero corruption found, zero repaired.
- SFC `/verifyonly` CBS evidence for the 08:47-08:49 run contains 386 `[SR] Verify complete` records, zero `Cannot repair`/corruption markers.
- No live `0x800707E7`, `0xC1900108`, profile-suffix mismatch, or `Owner.000` hits in current Panther `setupact.log`, `setuperr.log`, or `diagerr.xml`. Current UnattendGC `setuperr.log`, `diagerr.xml`, and `diagwrn.xml` are clean of result/error markers.
- No `WindowsUpdate\RebootRequired`, CBS `RebootPending`, `pending.xml`, `reboot.xml`, or pending package state exists. One unrelated `PendingFileRenameOperations` entry remains for `C:\Windows\System32\gamingservicesproxy_17.dll.0`.

## Historical separation

- `C:\Windows.old\WINDOWS\Panther\NewOs\Rollback\setupact.log` was created during the new run but was last modified at `01:28:09`; it contains the earlier rollback's `0x800707E7` and `0xC1900108` telemetry. It is archived old-attempt evidence, not a failure of the live `06:29-06:34` run.

## Nonterminal noise / separate issue

- Windows Update also logged two failures for Store app `9P8K5G2MWW6Z-AppUp.IntelArcSoftware` with `0x80073CF6`; Microsoft.WindowsAppRuntime.2 and PowerAutomateDesktop installed successfully. This does not invalidate the feature update or servicing result.
- Live Panther still contains nonfatal migration/plugin and legacy-package noise, but no terminal result code after the successful OOBE completion.

## Interpretation

The Windows Update repair/feature application succeeded and survived reboot. The target build is the same numeric Insider build `26340.10013` (a successful same-build refresh, not a build-number advance). The component store is clean by CheckHealth, ScanHealth/CBS, and repeated Servicing 1014 evidence; SFC verification also found no repair markers. Running the successful attempt while another account was active is consistent with avoiding the earlier Owner-profile collision, but the logs do not prove that account context was the sole cause.

## Exact next step

No servicing repair, rollback, cache deletion, or forced reboot is indicated. Preserve this evidence. If desired, handle the Intel Arc Store-app failure and the single gaming-services rename separately, then recheck only those states.
