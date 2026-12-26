# Executive summary

## Incident

On the Windows 11 Insider Experimental system currently displaying build 26340.9767 (underlying servicing build 26100.9767), Windows Update attempted the 26340.10013 quality update, package identity `Package_for_RollupFix~31bf3856ad364e35~amd64~~26100.10013.1.2`, KB5132193. The normal Windows Update attempt and an online DISM attempt using the target MSU failed with `0x800F0831`.

The failure was a CBS dependency-resolution failure, not a profile-migration failure. CBS could not find the direct EnterpriseClientSync Host FOD manifests at `10.0.26100.9750`:

* `Microsoft-Windows-EnterpriseClientSync-Host-FOD-Package~...~amd64~~10.0.26100.9750`
* the matching amd64 `en-US` package
* the matching wow64 package
* the matching wow64 `en-US` package

The system therefore stopped before the stage where Setup/First Boot would migrate the Owner profile. This distinction matters: the profile risk was monitored carefully, but this transaction never reached profile migration.

## Investigation path

1. The existing Windows Update/profile watcher was used during the original failure. It correlated Windows Update, CBS, Panther, User Profile Service, ProfileList, user directories, and process state.
2. The official 26340.9750/KB5127842 payload was obtained from a UUP-derived full MSU and independently inspected. Its standalone FOD CABs were only base `.6` payloads and did not solve the missing `.9750` metadata.
3. The full KB5127842 MSU was inspected as a combined container. Its internal WIM contained the exact official `.9750` MUMs required by CBS.
4. Those four MUMs were extracted from the official WIM, SHA-256 hashed, and staged into the live CBS package directory. The staged copies match the WIM source byte-for-byte; they are not synthetic manifests. The presence of `KB777777/KB777778` fields in the MUM XML is also present in the official Microsoft/UUP WIM copies.
5. KB5132193 was rerun online with `/NoRestart`. This time DISM completed successfully (`0x0`), CBS resolved the previously missing identities, and the target LCU entered `Install Pending`.

## Resolution status

The online servicing failure was resolved at the staging layer. The update is not fully committed until a normal reboot. No reboot was issued because the user explicitly needed the current Codex session and another process to remain available.

The authoritative successful transaction log is:

`H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\workbench-logs\add-target-msu-online-after-9750-metadata.log`

Key lines in that log:

* `Install exited. Error:[0x0]`
* `ReportEventInstallEnd: hr = [0x0]`
* `Reboot required=yes`
* `DISM.EXE: Image session has been closed. Reboot required=yes.`

The package-state capture is:

`H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\05-system-state\dism-online-get-packages.txt`

## Profile and data-migration findings

The original failed update stopped before profile migration. Across the watcher evidence and final capture:

* `C:\Users\Owner` remains the profile path for SID `S-1-5-21-136053933-1584102153-216078596-1001`.
* `C:\Users\Owner.000` and `C:\Users\Owner.001` are absent.
* No SetupHost/First Boot migration phase was observed for the failed attempt.
* No User Profile Service warning/error attributed to this transaction was observed.
* The Codex sandbox accounts and service were inspected but not changed.
* The AppX/service state for `OpenAI.Codex` and `CodexSandboxService.OpenAI.Codex` was captured.

After the eventual user-authorized reboot, the first checks should be read-only: build/UBR, CBS package states, `ProfileList`, existence of `Owner.000/.001`, User Profile Service events, `cversions.3.db`, and Codex/ChatGPT launch. Only then should SFC `/scannow` be considered.

## SFC finding

`sfc.exe /verifyonly` was run after the successful online stage and after TiWorker had stopped. It returned exit code `1` with:

`There is a system repair pending which requires reboot to complete. Restart Windows and run sfc again.`

This is expected for the current state and is not evidence of a new corruption finding. It is preserved in:

* `00-summary\sfc-verifyonly-readable.txt`
* `00-summary\sfc-verifyonly-exit-code.txt`

No `/scannow` command was run.

## Important correction to earlier reasoning

The earlier hypothesis that the `.9750` MUMs were synthetic placeholders was incorrect. The decisive evidence is the official internal WIM from KB5127842. The four staged MUMs are the official WIM copies and were byte-identical to the extracted source. The normal loose FOD CABs still do not provide the missing `.9750` direct manifest/catalog pairing; the full checkpoint container is what supplied the authoritative metadata.
