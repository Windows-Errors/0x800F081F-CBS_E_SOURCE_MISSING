# Windows Update/profile-migration monitor started

scope: Resume the exact prior Windows Update watcher, with extra attention to profile and data-migration evidence. Read-only observation only.
started_at: 2026-11-19T02:27:00Z
cwd: C:\

## targets

- watcher: `C:\Users\Owner\Documents\Codex\WindowsUpdateMonitor\Monitor-WindowsUpdate.ps1`
- watcher_pid: `32392`
- log: `C:\Users\Owner\Documents\Codex\WindowsUpdateMonitor\windows-update-monitor-20261118-182502.log`
- interval: 15 seconds

## evidence

- The exact watcher was found from the prior notes; no duplicate plugin, DISM watcher, or cache/module substitute was used.
- Live baseline had no `SetupHost.exe`, `WindowsUpdateBox.exe`, or `MoUsoCoreWorker.exe` process. `TiWorker.exe` and `TrustedInstaller.exe` were briefly active for background servicing, then both stopped; their 10-second CPU sample was unchanged at 0.48 and 0.02 CPU seconds respectively.
- Windows Update COM search returned `Count=0` applicable hidden-free software updates. ReportingEvents ended with successful detection of 0 updates.
- Current build is `26340.9767` (`Windows 10 Pro`, display version `26H2`). No `pending.xml` or Windows Update `RebootRequired` key was present.
- Profile baseline: SID `S-1-5-21-136053933-1584102153-216078596-1001` maps to `C:\Users\Owner`; `C:\Users\Owner.000` and `.001` are absent. `cversions.3.db` exists at 16,384 bytes.
- The only pending Session Manager rename is `*1\??\C:\WINDOWS\System32\gamingservicesproxy_17.dll.0`; it is not a profile path and is recorded as a baseline rather than attributed to migration.
- User Profile Service Operational had no warning/error events in the last 7 days. The Setup log had pre-existing servicing warnings (event 1015: 0 of 7 corruptions repaired), but no profile-migration warning/error in the baseline.

## changes

- Started the existing observer process only. No update, setup, reboot, service, registry, cache, profile, DISM, SFC, driver, or cleanup action was performed.

## verification

- PID `32392` command line was verified to run the exact Documents watcher with `-NoProfile`, 15-second interval, and a fresh log.
- The log contains `MONITOR_START`, `BASELINE`, repeated `SNAPSHOT` records, and the transition from background servicing workers to `processes=none`.

## rollback

- If the user cancels monitoring, stop only PID `32392`, verify it is absent, and preserve the log.

## unresolved

- No Windows Update download/install is active or currently offered, so no install phase, progress percentage, CPU trend, or migration result exists yet.
- The watcher records process/service/file/reporting state but not CPU deltas; CPU and profile migration will be sampled live when `SetupHost`/`WindowsUpdateBox` starts.

## next_step

- Keep PID `32392` running. When the user starts the target Windows Update or `setup.exe`, correlate CPU/I/O deltas, Panther/MOUPG phase text, CBS and ReportingEvents errors, User Profile Service events, ProfileList mapping, `Owner.000` allocation, and `cversions.3.db` access/timestamps. Do not repair, clean, rename, delete, reboot, or interrupt without explicit authorization.

## closeout

- At the user's request, stopped only watcher PID `32392` before any update or setup began.
- Verification: PID `32392` is absent after stop; no Windows Update, setup, profile, registry, service, cache, reboot, or repair action was performed.
- Preserved log: `C:\Users\Owner\Documents\Codex\WindowsUpdateMonitor\windows-update-monitor-20261118-182502.log` (45,834 bytes at stop), ending with `processes=none` and no update download/install transition.
- Next step: start a new watcher only when the user is ready to begin the update; use a new log and repeat the profile/data-migration baseline first.

## restarted

- At the user's request, started a fresh watcher instance: PID `15308`.
- Fresh log: `C:\Users\Owner\Documents\Codex\WindowsUpdateMonitor\windows-update-monitor-20261118-190220.log`.
- Verification: exact `-File` command line was confirmed and the log contains `MONITOR_START`, `BASELINE`, and `SNAPSHOT`.
- This starts observation only; no update/setup action was launched by the agent.

## observed_failure

- Download phase succeeded for `Windows 11 Insider Preview Quality Update (26340.10013)` at `2026-11-18 19:13:09 -08:00`; install began at `19:13:13`.
- Windows Update reported `AGENT_INSTALLING_FAILED` at `19:16:18.992 -08:00` with `0x800F0831`; the affected package is `Package_for_RollupFix...26100.10013.1.2`, identifier `KB5132193`.
- CBS identifies the first fatal dependency: missing `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package` manifests at `10.0.26100.9750` (amd64, wow64, and en-US variants). CBS marks the component store corrupt, cannot resolve the package, and ends with `RepairNeeded: yes`; no reboot was required.
- The failure occurred before profile migration: no `SetupHost.exe`, no Panther `setupact.log`/`setuperr.log`, no User Profile Service warning/error, `C:\Users\Owner` remains mapped to the existing SID, and `Owner.000/.001` are absent.
- Post-failure `TiWorker`/`TrustedInstaller` remained active but their CPU seconds were unchanged over 15 seconds and CBS size did not change in that sample; no agent repair or retry was started.

## failure_next_step

- Preserve the CBS/CbsPersist evidence and continue read-only observation for any Windows Update retry or USO repair. Do not retry, clean caches, replace manifests, run DISM, or alter the profile without explicit authorization.

## fod_source_investigation_20261119

- User-authorized inspection of `E:\LanguagesAndOptionalFeatures` from `D:\26100.1.240331-1435.ge_release_amd64fre_CLIENT_LOF_PACKAGES_OEM.iso` confirmed the official EnterpriseClientSync FOD neutral, WOW64, en-US, and language satellite CABs plus CompDB metadata. The neutral CAB contains signed `10.0.26100.1` MUM/CAT content.
- Microsoft documentation confirms the repository path: satellite FODs require `/Add-Capability` and a well-formed repository; an offline `/Export-Source` can build one, while hand-copying CABs is unsupported.
- Mounted matching `D:\Windows11_InsiderPreview_Client_x64_en-us_26340_9767.iso` Pro index 6 and ran offline `DISM /Image:<mount> /Export-Source /Source:E:\LanguagesAndOptionalFeatures /Target:H:\_working\WindowsUpdate\FOD-repository-26340.9767-WorkFolders /CapabilityName:Windows.WorkFolders.Client~~~~`. It succeeded and produced 806 files with metadata and all EnterpriseClientSync satellites.
- Online `DISM /Add-Capability` against that proper repository still failed `0x800F0912`. CBS recognized the metadata repository but could not resolve the live orphaned direct `EnterpriseClientSync-Host-FOD` manifest `10.0.26100.9750`; it logged `Store corruption, manifest missing`, `FOD: Missing payload`, and `No download package found in ActionList`.
- The current update WIM contains the exact `.9750` MUMs but no matching direct `.9750` CAT. A narrow local search found no direct `*EnterpriseClientSync*9750*.cat` under `C:\Windows` or `H:\_working\WindowsUpdate`.
- Direct online `/Add-Package` of the official `.1` neutral CAB was tested and failed `0xC1900401` after CBS retried Windows Update; `Reboot required=no`. `Get-WindowsCapability` remains `Windows.WorkFolders.Client~~~~ = Installed`; no new package install or profile change was observed.
- All temporary WIM mounts were discarded; matching ISO was detached. E: remains the original LOF ISO source. The Windows Update watcher remains stopped and no reboot was performed.

## fod_source_unresolved

- Evidence now separates the valid E: baseline repository from the current servicing gap: the CABs are usable source material, but the live 26340.9767 servicing chain lacks the current direct `.9750` manifest/catalog pairing needed to construct an install action.
- Exact next step is to locate an official matching `.9750` catalog/container (or use a same-build repair/in-place servicing path that reconstructs CBS) before any further live mutation. Do not manually copy/rename MUM/CAT files.

## online_msu_test_20261119

- UUP API build `26340.10013` target MSU was downloaded with aria2-next to `H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5132193-x64.msu`.
- Verified size `4,878,567,815` bytes and SHA1 `04661C81D3CB2F2D0EA64A91B7C6C712446858C3`, matching the UUP metadata. DISM enumerated the combined MSU and its embedded `Windows11.0-KB5132193-x64.mumx.esd`.
- User-directed online `DISM /Online /Add-Package /PackagePath:<MSU> /NoRestart` completed processing but failed `0x800F0831` at 2026-11-18 23:17:45 local. CBS again identified the missing direct EnterpriseClientSync Host FOD `.9750` MUM as the first fatal dependency; final DISM record says `Reboot required=no`.
- The MSU did stage/install the `Package_for_ServicingStack_10013...26100.10013.1.1` SSU, but the LCU was not installed. The current direct FOD package remains absent from `Windows\\Servicing\\Packages` except for older/child metadata.
- Adding the extracted MUMX to the FOD repository (root, raw `.mumx`, `.mumx.esd`, and nested `Windows\\Servicing\\MumX` variants) did not make online CBS initialize a source container; CBS continued to log `Source path does not contain a MumX directory` and the same missing `.9750` manifest.
- WinRE preflight is ready: `reagentc /info` reports Enabled, WinRE version `10.0.26100.9767`; no reboot has been issued. The profile remains untouched.

## offline_recovery_gate

- The next viable path is offline CBS servicing from WinRE/WinPE, not Setup/in-place upgrade: boot recovery, back up the servicing hive/packages/MumX, run offline `/Add-Package` against the full verified MSU, then offline `/Add-Capability` from the exported FOD repository, reboot normally, and verify profile mapping/CBS before retrying Windows Update.
- This requires an explicit reboot authorization. Do not use `reagentc /boottore` or restart until the user authorizes it.

## online_only_constraint_and_followup_20261119

- User explicitly rejected WinRE/reboot/offline servicing because Codex must remain available. No reboot, `reagentc /boottore`, WinRE, or offline live-OS servicing was used.
- The nested `KB5127842` update WIM was mounted read-only and verified to contain the exact signed `.9750` `EnterpriseClientSync-Host-FOD-Package` MUMs plus the matching signed `EnterpriseClientSync-Host-Opt-Package` MUM/CAT. It does not contain a matching direct FOD `.9750` CAT.
- Online `DISM /Add-Package` of the signed Opt `.9750` MUM returned success at the DISM layer but CBS classified it as `CbsInstallStateSuperseded`; no `.9750` Opt/FOD package files appeared in `C:\Windows\Servicing\Packages`.
- Online `DISM /Add-Capability Windows.WorkFolders.Client~~~~` against the proper repository still failed `0x800F0912`; CBS again logged the missing direct `.9750` FOD manifests.
- Online `DISM /Online /Cleanup-Image /RestoreHealth /Source:<candidate-folder> /LimitAccess` failed `0x800F0915` (`repair content could not be found anywhere`). `ScanHealth` again logged the missing `.9750` manifests and store corruption.
- All temporary WIM/MUMX mounts were discarded successfully; `dism /Get-MountedWimInfo` reports no mounted images. The profile remains `C:\Users\Owner`, `Owner.000/.001` are absent, and the CBS RebootPending key is absent.

## online_only_unresolved

- The remaining non-reboot route would be an explicit online removal/re-add of the `Windows.WorkFolders.Client~~~~` capability to clear the orphaned superseded package state, followed by a fresh `/Add-Capability` from the verified repository. This would temporarily remove the Work Folders feature and has not been run without user authorization.
- User authorized that capability removal/re-add attempt. Online `DISM /Remove-Capability Windows.WorkFolders.Client~~~~ /NoRestart` made no change and failed `0x800F0825` because CBS found the installed `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package~...10.0.26100.1746` child update (`KB5122055`, Security Update) still depends on the detached capability. Removing that child would be an additional security-update uninstall, not an ordinary capability removal, and was not forced.

## live_package_identity_and_codex_profile_20261119

- Read-only package identity correction: the live OS reports `DisplayVersion=26H2`, `CurrentBuild=26340`, `UBR=9767`, and `BuildLabEx=26100.6.amd64fre.ge_release_flt.260716-1700`. The active installed CU is `Package_for_RollupFix...26100.9767.1.2` / `KB5127910` (installed 2026-10-25). `KB5122055` / `Package_for_RollupFix...26100.1746.1.3` is present as a staged baseline package (`CurrentState=0x40`, `Baseline=1`, no install time), not the active installed CU. `KB5132186` is also present as a servicing-stack package.
- The `.1746` EnterpriseClientSync wrapper/direct FOD packages are staged child packages associated with KB5122055; the `.9767` WorkFolders direct/wrapper packages are the installed current feature payload associated with KB5127910. The earlier note's shorthand "installed ... .1746 child update" was imprecise; the CBS dependency relationship is real, but the package state is staged/baseline.
- No whole-rollup removal was run. A targeted child-package removal would be materially narrower than uninstalling `Package_for_RollupFix...26100.1746.1.3`, but it has not been validated as safe or executed. Do not remove all updates from the 26100.6 lineage; that would be a destructive branch transition, not the current online repair.
- Codex live state matches the profile-migration risk in issue #36235: `CodexSandboxOffline` has a real directory and `ProfileList` SID `...-1007` entry (`C:\Users\CodexSandboxOffline`, `State=4`); `CodexSandboxOnline` has an enabled local account but no profile directory/ProfileList entry. The installed AppX is `OpenAI.Codex` (ChatGPT-branded executable) and its `CodexSandboxService.OpenAI.Codex` service is running as LocalSystem. No user/profile mutation was performed.
- The KB5122055 metadata directory referenced by the `.1746` registry records is no longer present at its old `SoftwareDistribution` path; newer download folders contain KB5122055 CompDB metadata but no matching complete `.1746` payload was found in the read-only check. This resembles the metadata concern described in the Codex issue's later comment, but current online failure evidence still points first to missing `.9750` EnterpriseClientSync manifests.
- Exact next step: perform a read-only package dependency/owner graph check, then if explicitly authorized attempt only the required EnterpriseClientSync child package(s) with `/NoRestart`, capture CBS, and stop on any reboot/pending/profile side effect. Re-add WorkFolders from the verified FOD repository only after the graph is clean.

## mapping_files_and_package_graph_20261119

- Read-only audit of `C:\Users\Owner\Downloads\Windows11_26100_26H2_KB_Mapping_2026-11-19.csv` and adjacent `.xlsx` completed. CSV has 39 data rows; XLSX has four sheets: `26H2 Dev Experimental`, `26100 Retail LTSC`, `Base and Checkpoints`, and `Servicing Findings`. The relevant rows agree with the live system: 26340.9750 -> KB5127842 -> underlying 26100.9750; 26340.9767 -> KB5127910 -> underlying 26100.9767; 26340.10013 -> KB5132193 -> underlying 26100.10013; all use checkpoint `26100.6 / KB5122055`. The files contain build/source verification URLs but no direct MSU/UUP payload URLs yet.
- Read-only CBS package graph: `Package_for_RollupFix...26100.1746.1.3` is `Staged` (Get-WindowsPackage state 2; registry CurrentState 0x40) and `Baseline=1`. Its EnterpriseClientSync wrapper packages `.1746` (amd64 and wow64) are also staged and identify KB5122055; the direct EnterpriseClientSync FOD `.1746` package is staged, declares `Windows.WorkFolders.Client`, and is also marked `Baseline=1`; its Opt child is staged. The wrapper MUM contains the direct `.1746` FOD as its update payload, so this is not an isolated optional-package record.
- Current `.9767` direct/wrapper WorkFolders packages are installed (Get-WindowsPackage state 4; registry CurrentState 0x70) and associated with KB5127910. The `.9750` direct FOD records from KB5127842 remain registry-only state 0x50 for amd64/wow64/en-US; their MUMs are absent from `C:\Windows\Servicing\Packages`. Direct/wrapper `.9767` MUMs are also absent there, while the `.1746` MUM/CAT files are present.
- All old registry `InstallLocation` download directories for KB5122055 (`de724...`), KB5127842 (`79f2...`), and KB5127910 (`3dd...`) are absent. Only the current failed KB5132193 folder `2a6d...` remains with its metadata and partial package payload. A targeted `.1746` removal therefore risks removing a baseline dependency and cannot be assumed to be a safe child-only detach; no removal was attempted.
- Capability graph remains `Windows.WorkFolders.Client~~~~ = Installed`, `RestartNeeded=False`. No package, profile, registry, service, cache, or reboot mutation was performed in this audit.

## build_26340_10013_web_research_20261119

- BetaWiki and Microsoft release notes identify 26340.10013 as an Experimental-channel Windows 11 2026 Update build released 2026-11-16, delivered via enablement package KB5122776 over underlying 26100.10013 / KB5132193, with base build 26100.6. No build-specific note mentions EnterpriseClientSync, WorkFolders, profile migration, or 0x800F0831.
- Official Microsoft notes list the known issue that Task Manager CPU-speed display may stop updating; the build also introduces security baseline, dedicated Security page, FIDO2 passkey management, Remote Lock, Pluton provider, BitLocker PIN policy changes, Magnifier touch gestures, and Offline Maps removal. These are unrelated to the CBS/FOD failure.
- Reddit search found the exact 26340.10013 thread as a release-note announcement with no substantive user troubleshooting reports yet. Nearby 26340.9750 threads report shutdown hangs, desktop/taskbar/Explorer failures tied by one user to a SystemComposer feature override, and local sign-in/password failures. One commenter confirmed uninstalling KB5127842 and rebooting returned the system to 26340.9616; another reported reset/reinstall after repeated sign-in failure. These are anecdotal and not proof of the current FOD issue, but they reinforce caution with in-place servicing.
- Microsoft’s 0x800F0831 guidance describes a missing or incompletely applied CBS package and recommends identifying the package in CBS, obtaining a fresh matching package, and removing/reinstalling only when appropriate. This matches the live `.9750` missing-manifest evidence, but the user’s no-reboot constraint remains in force.
- Exact next step for the downloaded ISO: mount read-only, verify install image build/index, inspect `EnterpriseClientSync-Host-FOD` and wrapper MUM/CAT identities for `.9750`, `.9767`, and `.10013`, and compare them to the missing CBS records before running Setup or DISM. No ISO mount, package install, reboot, or profile mutation was performed during this research.

## iso_26340_10013_inspection_20261119

- User-mounted `E:` is a UDF Windows installation ISO labeled `CCCOMA_X64FRE_EN-US_DV9`; `E:\sources\install.wim` contains 11 editions, including Pro index 6. `dism /Image:<mount> /Get-CurrentEdition` reported `Image Version: 10.0.26340.10013`, `Current Edition: Professional`. `E:\provenance\provenance.json` identifies Microsoft build `26340.10013.amd64fre.wir_26h2_ge_release_svc_refresh.261115-1155.en-US`.
- Read-only Pro-image inspection found 27 EnterpriseClientSync/WorkFolders servicing files. The image has direct FOD and wrapper MUM/CAT pairs at `.1746`, base `.6` neutral/language MUM/CATs, and an `EnterpriseClientSync-Host-Opt` `.10013` CAT without a corresponding `.10013` MUM. No direct EnterpriseClientSync `.9750` MUM/CAT pair or direct `.10013` FOD MUM/CAT pair exists in `Windows\\Servicing\\Packages`; no EnterpriseClientSync CAB exists elsewhere in the mounted image.
- The image's FOD CompDB (`Windows\\servicing\\FodMetadata\\metadata\\DesktopTargetCompDB_FOD_Neutral.xml` and `..._en-us.xml`) advertises `Windows.WorkFolders.Client` with payload versions `10.0.26100.6` and paths under `FeaturesOnDemand\\...`, but the ISO/mounted image has no `FeaturesOnDemand` payload directory. The image does contain WorkFolders binaries in WinSxS, including an `enterpriseclientsync-host` folder at `10.0.26100.10013`; observed file versions are mixed (`WorkfoldersControl.dll` 10013, `WorkFolders.exe`/`workfolderssvc.dll` 9767, `WorkFoldersShell.dll` 9482), so binaries are not equivalent to a complete FOD servicing source.
- This ISO is therefore a valid exact target image and a plausible full image-based CBS reconstruction path, but it is not a self-contained online FOD repository for the missing `.9750` package. Do not treat the `.1746` metadata, the orphan `.10013` Opt catalog, or WinSxS binaries as a safe direct `/Add-Package` substitute.
- Both temporary DISM mounts were unmounted with `/Discard`; final `dism /Get-MountedWimInfo` reported no mounted images. No online package, profile, registry, service, reboot, or Setup action was performed.
- Next step: preserve the ISO and, if pursuing it, analyze Setup/compatibility and migration behavior read-only before deciding whether a user-authorized in-place upgrade is acceptable; an online direct FOD repair remains unresolved.
