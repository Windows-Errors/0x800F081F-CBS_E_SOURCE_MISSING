# DISM target update post-reboot verification

scope: Verify the user-authorized reboot after the successful online DISM/CBS staging of KB5132193 / build 26340.10013.
verified_at: 2026-11-19T15:41:55Z
cwd: C:\

## evidence

- Last boot: 2026-11-19 07:16:34 local (System Event 12 at 07:16:35); shutdown began at 07:15:38 local.
- OS is Microsoft Windows 11 Pro Insider Preview, build `26340.10013`, display version `26H2`.
- `Package_for_RollupFix...26100.10013.1.2` is `Installed` (install time 2026-11-19 15:15:13 local); prior `...26100.9767.1.2` is `Superseded`; the 10013 servicing-stack package is `Installed`.
- `Windows.WorkFolders.Client~~~~` remains `Installed`.
- CBS `RebootPending`, Windows Update `RebootRequired`, and `PendingFileRenameOperations` are all absent.
- Owner SID `S-1-5-21-136053933-1584102153-216078596-1001` still maps to `C:\Users\Owner`; profile is loaded and no `Owner.000`/`.001` replacement exists.
- The four official `.9750` EnterpriseClientSync MUMs are present in `C:\Windows\Servicing\Packages`, confirming the metadata repair survived the reboot.

## verification

- `sfc.exe /verifyonly` completed at 100% with exit code 0 and reported: `Windows Resource Protection did not find any integrity violations.`
- Targeted package/capability/profile checks were read-only. No package, registry, profile, service, cache, or reboot mutation was performed during verification.

## post-boot DISM ScanHealth correction

- A fresh read-only `DISM /Online /Cleanup-Image /ScanHealth` completed with process exit code 0, but the result was **`The component store is repairable.`** It is not clean.
- CBS recorded 6 corruptions during the scan: 4 CBS manifest corruptions and 2 CSI payload corruptions. The affected payload entries are the staged `.1746` FOD metadata files `DesktopTargetCompDB_Conditions.xml` and `DesktopTargetCompDB_FOD_Metadata_Neutral.xml`; `Total Repaired Corruption: 0`, `Unrepairable content found: False`, and `RepairNeeded: yes`.
- This does not undo the successful target update commit: build `26340.10013` is installed, prior `.9767` is superseded, reboot flags are clear, and SFC verify-only passed. It means the original missing-manifest servicing blocker is resolved while residual component-store corruption remains.

## unresolved

- An authorized source-only `/RestoreHealth` attempt was run against `wim:E:\sources\install.wim:6` with `/LimitAccess`. It returned `0x800F0915` (`CBS_E_REPAIR_CONTENT_MISSING`); no corruption was repaired.
- The exact E: source is Microsoft 26340.10013 Pro media and matches the live build/edition, but its WIM does not contain the required four `.9750` EnterpriseClientSync MUM/CAT replacement pairs or the two `.1746` FOD metadata payload files.

## corruption attribution

- The four `CBS Catalog Missing` records are one family: `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package` `.9750` for amd64 neutral, amd64 en-US, wow64 neutral, and wow64 en-US. They are the same dependency family that caused the original `0x800F0831` update failure, not four unrelated failures.
- The two CSI payload corruptions are both files in the staged `Microsoft-Windows-FodMetadataServicing-Desktop-Metadata` `.1746` baseline: `DesktopTargetCompDB_Conditions.xml` and `DesktopTargetCompDB_FOD_Metadata_Neutral.xml`.
- CBS explicitly kept the `.1746` FOD metadata and `Package_for_RollupFix...26100.1746.1.3` baseline packages out of the removal list. This argues against component cleanup before repair; cleanup would not restore the missing catalogs or repair these payloads.

## recommended_sequence

1. Preserve the current CBS/DISM evidence (already done).
2. Do not run `/StartComponentCleanup` or `/ResetBase` before repair; neither is a corruption repair, and `ResetBase` would reduce rollback options.
3. Select and verify a source that contains the matching `.9750` catalog/container and `.1746` FOD metadata, then run one controlled `/RestoreHealth` attempt.
4. Run `sfc /scannow` after RestoreHealth, then repeat `DISM /ScanHealth` and verify package/profile state.
5. Only after DISM reports healthy should optional component cleanup be considered.

## source_inventory_20261119

- `E:` is now mounted as Microsoft 26340.10013 media; `E:\provenance\provenance.json` identifies `26340.10013.amd64fre.wir_26h2_ge_release_svc_refresh.261115-1155.en-US`, and `E:\sources\install.wim:6` is Windows 11 Pro matching the live build/edition.
- The workbench preserves the exact 26340.9750/10013 MSUs, WIMs, base `.6` FOD CABs, `.9750` MUMs, and the 26340.9767 FOD metadata CABs.
- No verified standalone matching direct-FOD `.9750` CAT set was found in the preserved sources; the available `.9750` direct-FOD CABs are the base `.6` payloads, while the official `.9750` WIM evidence carries the needed MUM metadata through the full update container.
- The controlled E: `/RestoreHealth` proved the source is build-correct but content-incomplete: CBS again reported exactly the same 6 residuals (four `.9750` catalog/MUM pairs and two `.1746` payload files). Do not point DISM at a similarly named but mismatched CAB/WIM or manually copy catalogs.

## next_step

- Do not run component cleanup, `ResetBase`, or SFC repair yet. The next safe action is to identify and hash-verify a full matching package/container that supplies the four `.9750` catalog/MUM pairs and the two `.1746` payloads, then run one controlled repair with that complete source. The exact E: WIM cannot finish this repair.

## restorehealth_e_result_20261119

- Log: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\DISM\restorehealth-e-install-wim-index6-20261119.log`.
- Result: process exit `0` with DISM/CBS HRESULT `0x800F0915`; CBS summary: total detected corruption `6`, total repaired `0`, `RepairNeeded: yes`, reboot required `no`.
- CBS explicitly reported no replacement manifests for the four `.9750` EnterpriseClientSync identities and no replacement payload for both `.1746` DesktopTargetCompDB XML files. No mounted WIM remains.

## restorehealth_fod_repository_result_20261119

- A second authorized source-only `/RestoreHealth` attempt used the preserved `H:\_working\WindowsUpdate\FOD-repository-26340.9767-WorkFolders` source with `/LimitAccess`.
- Result: DISM/CBS again returned `0x800F0915` (`CBS_E_REPAIR_CONTENT_MISSING`); exactly 6 corruptions were detected and 0 repaired; `RepairNeeded: yes`; reboot required `no`.
- The source contains the real metadata CABs and matching XML filenames, but their package identity is the older `10.0.26100.1` metadata package, not the staged `.1746` payload copy. It did not satisfy the four `.9750` catalog/MUM repairs or the two `.1746` CSI payload repairs.
- Log: `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\DISM\restorehealth-fod-repository-26340-9767-20261119.log`.

## cumulative_baseline_container_check_20261119

- `H:\_inbox\Cumulative-Baseline_BUILD` contains large files named `.msu` that are actually WIM content containers. The newest verified file is `KB-5127648.msu`, SHA256 `8A1067C763121953876E2E0DCBF5E2C5832545A44EF6BABA362938287E05FCFB`.
- Its nested `Windows11.0-KB5127648-x64.wim` contains 176 EnterpriseClientSync CAT/MUM files, all version `10.0.26100.9711`; focused search found `ECS9750=0` and no `DesktopTargetCompDB_Conditions.xml` or `DesktopTargetCompDB_FOD_Metadata_Neutral.xml` files.
- Therefore this archive is a valid older cumulative container but is not a safe source for the live `.9750`/`.1746` residuals. Both temporary mounts were discarded/cleaned; `DISM /Get-MountedWimInfo` reports no mounted images.
- Do not run another RestoreHealth against the `.9711` container. The next safe step remains locating a full container that carries the exact `.9750` CAT/MUM pairs and matching `.1746` FOD payloads.
