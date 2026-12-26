## Scope

Read-only forensic follow-up to the 2026-10-27 Windows Insider 26340.9767 installation rollback, plus authorized removal of PowerShell transcription policy settings. No profile-path, ProfileList, cache, service, update, or reboot remediation was performed.

## Confirmed failure chain

- Windows Update staged and committed Windows 11 Insider Preview Feature Update 26340.9767, then failed during First Boot -> Migrate data.
- `C:\$WINDOWS.~BT\Sources\Panther\setupact.log` at 2026-10-27 08:07:17 recorded Setup requesting `C:\Users\Owner`, User Profile Service creating `C:\Users\Owner.000`, conflicting content under `C:\Users\Owner\AppData\Local\Microsoft\Windows\Caches[cversions.3.db]`, and aborting with `0x800707E7`.
- `setuperr.log` recorded the same profile suffix mismatch and migration failure. Windows Update Event 20 at 08:12:36 recorded failure `0x800707E7`; rollback completed afterward.
- Current live registry remains mapped correctly: Owner SID -> `C:\Users\Owner`; no persistent `Owner.000` directory/profile key remains.
- Current OS reports build 26340, UBR 9767. This attempt was a repeat/reconciliation of an already-present build, not a missing payload application.

## PowerShell transcription investigation and change

- Research found a matching Microsoft-hosted community report where PowerShell transcription created files during First Boot migration and caused the same `0x800707E7 / 0x3000D` suffix mismatch pattern. Microsoft documentation confirms transcription policy auto-starts transcripts for PowerShell and PowerShell-hosted applications.
- Before change, transcription policy existed at HKLM/HKCU Windows PowerShell and HKLM PowerShellCore scopes with `EnableTranscripting=1`; configured output was `D:\Powershell-Logging`.
- User explicitly authorized complete removal. Existing policy keys were exported to `C:\Users\Owner\Documents\PowerShell-Transcription-Policy-Backup-20261027-084834`.
- Removed exact transcription subkeys (no unrelated PowerShell policy changes):
  - `HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription`
  - `HKCU\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription`
  - `HKLM\SOFTWARE\Policies\Microsoft\PowerShellCore\Transcription`
  - `HKCU\SOFTWARE\Policies\Microsoft\PowerShellCore\Transcription` (was absent; delete returned not found)
- `OutputDirectory` policy setting is gone. Current shell was not transcribing. The configured output directory was empty and was not deleted.
- Verification: `gpresult /scope computer /r` and `/scope user /r` show only Local Group Policy; exact registry queries report all four transcription keys absent.
- Transcription was not restored and must remain disabled unless the user explicitly requests otherwise.

## Retained Windows Update payload

- `C:\Windows\SoftwareDistribution\Download\9e981b09604f96b4` was created at 07:00:22 for this attempt and remains after rollback.
- It contains the 26340.9767 staged payload: `Package_for_RollupFix~~amd64~~26100.9767.1.2`, Metadata, SetupDUCabs, `OSInstallPlan.xml`, `ActionList.xml`, `WindowsUpdateBox.exe`, ESD/CAB/WIM payloads, and FOD content.
- Root direct files total approximately 164 files / 3.78 GiB; nested content adds more. `SharedFileCache` was updated at 07:00:36. Several other hash-named Download directories are older or empty leftovers.
- No Download cleanup or deletion was performed.

## Evidence vs inference

- Proven: Setup aborts on the `Owner` profile suffix mismatch and names `cversions.3.db` as conflicting content.
- Not proven: the exact process/order that recreates or places `cversions.3.db` during Setup. The current file timestamp is after the fatal event and is not valid writer provenance.
- PowerShell transcription is a plausible migration interferer and has now been removed, but the local Setup log named the Property System cache artifact, not a transcript file.

## Rollback / next step

- Transcription policy rollback files are under the backup directory above; do not restore them for the next upgrade attempt.
- Before any retry, run a fresh read-only preflight: confirm transcription keys remain absent, confirm no transcript process/output, confirm Owner ProfileList mapping, and preserve current Panther/Rollback logs.
- Do not change `lusrmgr.msc`, `ProfileImagePath`, ProfileList, or delete/move the Owner profile based only on this note. Do not delete the retained Download payload until its role in the next retry is decided.
