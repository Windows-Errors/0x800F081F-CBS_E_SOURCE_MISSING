# Windows 11 26H2 / EnterpriseClientSync servicing incident

Evidence bundle date: 2026-11-19
Machine: Windows 11 Insider Experimental channel, Pro
Current interactive session was deliberately left running. No reboot was performed while this bundle was collected.

## What happened

Windows Update attempted the 26340.10013 / underlying 26100.10013 quality update (`KB5132193`). The first attempts failed with `0x800F0831`. CBS identified four missing direct `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package` manifests at version `10.0.26100.9750` (amd64 neutral, amd64 en-US, wow64 neutral, wow64 en-US). This occurred before SetupHost, First Boot, or profile migration began; the observed profile failure was not reached in this attempt.

## What solved the online staging failure

The full 26340.9750 checkpoint MSU (`KB5127842`) contains an internal WIM. The official WIM contains the exact four `.9750` EnterpriseClientSync MUM files that CBS was missing. They were extracted, verified byte-for-byte against the official WIM, and staged into `C:\Windows\Servicing\Packages` using a temporary TrustedInstaller-token copy path. Source backups are preserved at:

`H:\_working\WindowsUpdate\official-9750-ecs-store-backup-20261119`

The target `KB5132193` MSU was then applied online with `/Online /Add-Package /NoRestart`. DISM and the package transaction returned `0x0`; the log says `Reboot required=yes`, and `/NoRestart` successfully prevented a reboot. CBS resolved the four missing identities and staged the 26100.10013 LCU.

## Current state

The system is intentionally in a pending-commit state:

* `Package_for_RollupFix...26100.10013.1.2`: `Install Pending`.
* Previous `...26100.9767.1.2`: `Uninstall Pending`.
* `CBS_RebootPending=True`.
* Windows Update's `RebootRequired` registry flag was false in the capture; CBS is the authoritative pending flag for this transaction.
* No reboot, WinRE boot, in-place upgrade, capability removal, or profile repair was performed.
* `C:\Users\Owner` is still mapped to the same SID. `C:\Users\Owner.000` and `C:\Users\Owner.001` do not exist.
* No First Boot/profile migration evidence was observed in the collected setup, profile-service, or Panther logs.

## SFC result

Only the read-only command `sfc.exe /verifyonly` was run. It returned exit code `1` because a system repair is pending and requires a reboot. It made no repair and no file changes. Do not run `/scannow` before the pending update is committed; after the user-authorized reboot, run SFC again and preserve the result.

## How to use this bundle

Start with `executive-summary.md`, then `detailed-timeline.md`. `01-servicing-logs` contains CBS, DISM, DPX, and preserved workbench logs. `02-windows-update-logs` contains Windows Update and DataStore logs. `03-panther-setup-logs` contains Panther/Setup traces. `04-package-evidence` contains the official `.9750` metadata and WIM inspections. `05-system-state` contains the point-in-time state capture. `06-event-logs` contains exported EVTX logs. `07-hashes` contains the SHA-256 inventory for 1,215 dossier files; the manifest files and run log are explicitly excluded from their own manifest. `08-attribution` separates Microsoft/UUP/user/local-tool/Codex provenance. `09-large-payload-references` records large source payloads that were not duplicated into this bundle, including computed source SHA-256 values.

This folder intentionally contains complete local paths and unredacted diagnostic data, per the request. Review it before sending anywhere other than Microsoft Feedback Hub or Microsoft employees.
