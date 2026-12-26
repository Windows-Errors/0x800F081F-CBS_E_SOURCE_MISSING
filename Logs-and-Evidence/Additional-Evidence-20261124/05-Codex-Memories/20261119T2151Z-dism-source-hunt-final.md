# DISM post-reboot verification and residual source hunt

Timestamp: 2026-11-19 21:51 UTC

## Evidence

- Post-authorized reboot committed image build `26340.10013`; the `26100.10013` rollup and FOD metadata packages are `Installed`, while `26100.1746` remains `Staged` and `.9767` is `Superseded`.
- Owner profile remains intact; no profile migration residue was observed. No DISM or DISMHost process remains.
- Fresh ScanHealth after all source tests: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\16-post-source-hunt-scanhealth\dism-scanhealth-post-source-hunt-20261119-2136.log`.
- ScanHealth still records six residuals: four missing `.9750` EnterpriseClientSync FOD catalogs and two `.1746` CSI payload corruptions (`r\DesktopTargetCompDB_Conditions.xml` and `r\DesktopTargetCompDB_FOD_Metadata_Neutral.xml`). `Total Repaired Corruption: 0`; no reboot required.
- The exact ISO source `E:\sources\install.wim:6` RestoreHealth reached 100% but returned `0x800F0915`; package/pending state did not change.
- The prior assembled direct-root source used `.9767` `r\` bytes. Its transaction marked two files fixed, but the fresh ScanHealth proves those bytes were not the exact `.1746` replacement payloads.
- `KB5122055` contains exact `.1746` package metadata and PSF map entries for the expanded `f\` streams, but no `r\` entries. Its direct WIM source test stalled before a CBS transaction and was terminated; no live state change resulted.
- The `r\` files are PA31 reverse-deltas, not ordinary XML. The existing `.9767` bytes reconstruct the `.1746` expanded XML from a `.9767` source, but CBS still rejects them as `.1746` replacement payloads. No generated delta was injected.
- Final safety check: `dism /Get-MountedWimInfo` reports no mounted images; `dism /Online /Cleanup-Image /CheckHealth` still says the component store is repairable.

## Unresolved

The exact `.1746` resource/reverse-delta payloads and the four exact `.9750` EnterpriseClientSync CAT files are still not available in a verified source. Do not repeat the unchanged ISO or assembled `.9767` source, and do not run ResetBase or reboot automatically.

## Exact next step

Obtain a Microsoft-serviced source containing the full `.1746` FOD metadata resource stream (`r\` payloads) plus the four `.9750` EnterpriseClientSync CAT/MUM pairs. Validate hashes and source layout first, then run one controlled online RestoreHealth and a fresh ScanHealth. Keep the current system state unchanged until that source exists.
