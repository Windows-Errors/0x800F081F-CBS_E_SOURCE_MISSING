# Draft Reddit / Feedback Hub report

## Title

Windows 11 Insider 26340.10013 / KB5132193 failed 0x800F0831 because CBS lacked EnterpriseClientSync Host FOD .9750 manifests; full KB5127842 internal WIM repaired online staging

## Summary

On an Insider Experimental Windows 11 Pro system at 26340.9767, Windows Update repeatedly failed the 26340.10013 update (`KB5132193`, underlying 26100.10013) with `0x800F0831`. CBS repeatedly identified missing direct `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package` manifests at `10.0.26100.9750` for amd64, wow64, and en-US variants. The failure happened before profile migration; no `Owner.000` or `Owner.001` directory was created.

## What was tried

The matching ISO/FOD repository and loose EnterpriseClientSync CABs were inspected. They contained base `.6`/`.1` content but not the required direct `.9750` metadata. Online Add-Capability and RestoreHealth attempts did not repair the orphaned CBS dependency. The full KB5127842 checkpoint MSU was then inspected as a combined container. Its internal WIM contained the exact official `.9750` MUMs.

## What worked

The four MUMs were extracted from the official internal WIM, SHA-256 verified, and staged into `C:\Windows\Servicing\Packages` with a TrustedInstaller-token copy path. The current KB5132193 MSU was rerun online with `/NoRestart`. DISM returned `0x0`, CBS resolved the missing identities, and the target package entered `Install Pending`. The transaction requested a reboot; no reboot was performed during the investigation.

## Current status

`CBS_RebootPending=True`; the target LCU is pending commit and the previous `.9767` LCU is uninstall-pending. `sfc /verifyonly` was run read-only and refused to scan because a reboot is pending. No `sfc /scannow` was run. The Owner SID still maps to `C:\Users\Owner`; `Owner.000/.001` are absent. Post-reboot verification remains necessary.

The full evidence bundle, including CBS/DISM/Panther/Windows Update logs, event logs, package evidence, profile registry export, exact hashes, and provenance, is under:

`H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19`

