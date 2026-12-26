# Detailed timeline and technical handoff

All paths below are absolute Windows paths. Times in the servicing logs are local Pacific time unless the individual log says otherwise.

## Baseline and original failure

The existing monitor was started before the update and then retained the profile-migration evidence. Baseline state was build 26340.9767 / underlying 26100.9767. The Owner SID was mapped to `C:\Users\Owner`; no `Owner.000` or `Owner.001` directory existed. The watcher recorded process, CBS, Windows Update, Panther, ProfileList, `cversions.3.db`, and User Profile Service state.

The target update downloaded successfully and began installation. Windows Update reported `AGENT_INSTALLING_FAILED` with `0x800F0831` for KB5132193 / 26100.10013. CBS named the first fatal dependencies as direct EnterpriseClientSync Host FOD manifests at `.9750` for amd64, wow64, and language variants. The failure happened before SetupHost, First Boot, profile migration, or data-copy work.

## Source and package investigation

The matching LOF ISO source at `E:\LanguagesAndOptionalFeatures` was inspected. It is valid official FOD source material for the 26100 line, but its EnterpriseClientSync CABs carry base `.1`/`.6` content and do not recreate the live orphaned `.9750` direct manifests. An exported FOD repository was built and tested; online Add-Capability still failed with `0x800F0912` because CBS could not resolve the live `.9750` direct identity.

The full KB5127842 MSU was downloaded and verified locally. It is a combined UUP/Turbo-style container containing a MUMX ESD, internal WIM, PSF, and servicing-stack content. The extracted internal WIM is:

`H:\_working\WindowsUpdate\UUP-26340.9750-EnterpriseClientSync\msu-wim-inspect\Windows11.0-KB5127842-x64.wim`

Inspection found the exact four direct EnterpriseClientSync `.9750` MUMs. There were no separate direct `.9750` CAT files in the WIM; the metadata is carried by the full update container and CBS transaction.

## Metadata staging

The following official WIM MUMs were copied into `C:\Windows\Servicing\Packages` through a temporary TrustedInstaller-token copy path. The originals and rollback copies were retained at:

`H:\_working\WindowsUpdate\official-9750-ecs-store-backup-20261119`

SHA-256 values:

| Package role | SHA-256 |
|---|---|
| amd64 neutral | `9A02BF9200EC498017964F0485C2D71D7CF7C3B46A4DB7D4F1C8B40205AA930F` |
| amd64 en-US | `B66FB30A619DE0E3DED6BD5F6C46EF2032B851D6462E2A58A6A221F0EEB7F5F5` |
| wow64 neutral | `79611F7FE9211A91D5E0838C3097DC77D6C2115B3234F6CCCD62B3196BC3D6F3` |
| wow64 en-US | `64ED937BACBCA6AF1E7F86A615BE483EED9B2976BFF672AC1835D2582B35FEDB` |

The MUMs in the earlier repair-candidate directory were byte-identical to the official WIM copies. This disproved the prior synthetic-manifest concern.

## Successful online retry

The current target MSU was rerun online:

`Windows11.0-KB5132193-x64.msu`

The exact command was an online DISM Add-Package transaction with `/NoRestart`. The preserved log is:

`H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\01-servicing-logs\workbench-logs\add-target-msu-online-after-9750-metadata.log`

CBS now resolved the four `.9750` identities, treated them as superseded/available metadata, and recognized the higher `.10013` package. The target rollup entered `Install Pending`; the old `.9767` rollup entered `Uninstall Pending`. The transaction returned success and requested a reboot. `/NoRestart` prevented any reboot.

## Final live state before handoff

The state capture was performed after the successful stage and includes DISM package state, registry, profiles, AppX/service state, processes, mounted-WIM status, pending-reboot flags, and drive space. The central flag is:

`CBS_RebootPending=True`

No mounted WIM remained. TiWorker was no longer active in the post-stage process sample. The system remains usable for the current session but should not be treated as fully updated until reboot and post-boot verification complete.

## SFC check

The only integrity check run before handoff was `sfc.exe /verifyonly`. It returned exit code 1 and refused to scan because the update has a pending repair requiring reboot. This is preserved as raw and normalized text. No `/scannow`, DISM repair, cache deletion, profile repair, registry edit, or reboot was run after the successful stage.

## Safe next step

When the user is ready and the other Codex work is finished, perform one normal user-authorized reboot. After boot, collect a new read-only state capture before attempting any repair. Verify build `26340.10013`, the LCU state, absence of `Owner.000/.001`, SID/ProfileList continuity, `cversions.3.db`, User Profile Service events, and Codex/ChatGPT launch. Then run `sfc /verifyonly` or `/scannow` as appropriate and add the post-boot logs to this same dossier.
