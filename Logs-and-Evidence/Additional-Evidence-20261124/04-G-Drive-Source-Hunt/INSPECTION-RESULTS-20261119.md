# 26340 cumulative inspection handoff - 2026-11-19

## Verified archive

- Download runner completed with 14/14 MSUs verified and 0 failures.
- Archive root: `G:\Cumulative-Baseline-26340-Insider-2026-11-19`.
- Each receipt under `verification\` records the SHA-1/SHA-256 verification.

## Read-only inner-WIM inspection

The verified inner WIM from each completed container was applied to a scratch directory with DISM `/Apply-Image`; no live image or component store was changed.

- `26340.9750 / KB5127842`: contains the four exact `EnterpriseClientSync-Host-FOD-Package` `.9750` MUMs. Their SHA-256 hashes match the previously successful official repair source byte-for-byte.
- `26340.9354 / KB5124058`, `26340.9212 / KB5124038`, and `26340.9233 / KB5124042`: contain only their own ECS wrapper/neutral MUMs (`.9354`, `.9212`, `.9233` respectively).
- Earlier inspected 26340 containers (`.10013`, `.9882`, `.9843`, `.9767`, `.9616`, `.9596`, `.9577`, `.9502`, `.9482`) likewise did not expose the damaged payloads.
- Exact `DesktopTargetCompDB_Conditions.xml` and `DesktopTargetCompDB_FOD_Metadata_Neutral.xml` were not found in any inspected cumulative inner WIM.

## Decision / next step

Do not run component cleanup, ResetBase, or live `/RestoreHealth` from this archive yet. The archive is a confirmed source for the `.9750` ECS metadata half, but it is not a complete source for the damaged `.1746` FOD metadata XML half. Next source hunt should target the matching FOD/repository metadata package or a full build-matched UUP/FOD repository that contains those two XML payloads. Preserve the `.9750` source and hash evidence for the eventual controlled repair.

## Controlled repair attempt - 2026-11-19 18:42-18:44 UTC

The live component was checked before repair. The `.1746` component had the two expanded XML files, but its `r\` payload directory was missing. The healthy `.9767` component supplied the matching PA31 compressed payload bytes; the staged source was assembled at:

- `G:\Cumulative-Baseline-26340-Insider-2026-11-19\repair-source-1746`
- Source base: `H:\_working\WindowsUpdate\FOD-repository-26340.9767-WorkFolders`
- Added `.1746` manifest/package metadata and the four previously hash-verified `.9750` ECS MUMs.
- No live files were copied directly and no component cleanup or `ResetBase` was run.

Command executed:

```text
dism.exe /English /Online /Cleanup-Image /RestoreHealth /Source:G:\Cumulative-Baseline-26340-Insider-2026-11-19\repair-source-1746 /LimitAccess /LogPath:G:\Cumulative-Baseline-26340-Insider-2026-11-19\logs\restorehealth-1746-rsource.log
```

DISM reached 100% but returned `0x800F0915` because CBS still lacked these exact `.9750` catalogs:

- `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package~31bf3856ad364e35~amd64~~10.0.26100.9750.cat`
- `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package~31bf3856ad364e35~amd64~en-US~10.0.26100.9750.cat`
- `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package~31bf3856ad364e35~wow64~~10.0.26100.9750.cat`
- `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package~31bf3856ad364e35~wow64~en-US~10.0.26100.9750.cat`

The same CBS transaction recorded both damaged `.1746` payloads as `(Fixed)` and `Total Repaired Corruption: 2`:

- `r\DesktopTargetCompDB_Conditions.xml`
- `r\DesktopTargetCompDB_FOD_Metadata_Neutral.xml`

Post-repair verification found the `r\` directory and both files, byte-for-byte equal to the healthy `.9767` source (SHA-256 `0055FFA4FC2F45BC8C7C04C3B5F9D4D437CBD581BE6F3182EDB1F5CA9B5879A8` and `E55F2082AA80EE85EC5A1CACCDF2CA25A0B05DF32C53FBFBC8C7723B4485924D`). However, a fresh `/ScanHealth` completed successfully but still reported the component store as repairable, listing the same two payload records plus the four missing catalogs. Therefore the servicing store is improved but not clean yet; do not claim a complete DISM repair.

The exact `.9750` UUP package CABs were verified locally under `H:\_working\WindowsUpdate\UUP-26340.9750-EnterpriseClientSync` (all four SHA-1s match the 26340.9750 API receipt), but their internal package catalogs are version `10.0.26100.6`, not the missing `10.0.26100.9750` catalogs. They are not substituted or renamed.

## Current next step

Continue source discovery only for the four signed `.9750` ECS FOD package catalogs (or a complete package source that contains them). Do not run `ResetBase`, component cleanup, SFC, or a second `/RestoreHealth` with the same incomplete source until those catalogs are found. Preserve the successful two-payload repair evidence and the two verification logs:

- `logs\restorehealth-1746-rsource.log`
- `logs\scanhealth-post-1746.log`

No pending reboot, `pending.xml`, or CBS package-pending registry flag was present after the attempt.
