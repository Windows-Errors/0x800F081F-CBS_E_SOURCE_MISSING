# PowerShell scripts

The initial repository import omitted some of the PowerShell scripts used to investigate the servicing failure. This directory restores the recovered originals and provides portable, read-only versions of the evidence-collection, hashing and monitoring tools.

The subject remains **0x800F081F — CBS_E_SOURCE_MISSING**. Package and build numbers in the archived scripts belong to the original incident; they are not defaults for other machines.

## Reusable tools

| Script | Purpose | Parameters |
|---|---|---|
| [Collect-ServicingState.ps1](Evidence-Collection/Collect-ServicingState.ps1) | Capture the installed build, DISM package/feature inventory, mounted WIMs, capabilities, services and pending reboot state | `-OutputDirectory`, optional `-IncludeProfileEvidence` |
| [Get-PayloadHashes.ps1](Hash-Verification/Get-PayloadHashes.ps1) | Hash explicitly selected candidate files; record sizes, SHA-256 and SHA-1 | `-SourcePath`, `-OutputPath` |
| [Get-DossierHashes.ps1](Hash-Verification/Get-DossierHashes.ps1) | Produce a recursive evidence inventory with actual tab-separated fields and SHA-256 | `-EvidenceRoot`, `-OutputPath` |
| [Monitor-WindowsUpdate.ps1](Monitoring/Monitor-WindowsUpdate.ps1) | Time-bounded observation of build, servicing processes, reporting events, log activity and pending reboot indicators | `-LogPath`, optional `-TargetVersion`, `-IntervalSeconds` (15), `-MaxSamples` (120) |

Use a Windows PowerShell or PowerShell session with the privileges needed to read the selected evidence; the collector's online DISM queries generally require elevation. Supply your own existing output directory or a new output filename in an existing directory. These tools do not create parent directories or overwrite existing evidence. No script installs updates, adds/removes packages, changes Windows servicing state or restarts the system.

The collector records errors and DISM exit codes; examine them before interpreting the capture. The monitor ends after its configured sample count or interruption. It does not infer a completed update from process activity, a reporting log match, or a pending-reboot flag.

Source paths and exact package identities must be derived from the machine being investigated, not blindly substituted from the case study. Hash stable copies where possible; hashes of mutable files are point-in-time observations. Hydrate any Git LFS pointers before hashing their actual payloads. SHA-1 is retained for comparison with recorded source metadata, not as standalone proof of trust.

Review outputs for sensitive data before sharing. Profile/account evidence is opt-in, but even ordinary Windows Update logs can expose machine or user details.

## Historical scripts and results

The five recovered source scripts are retained unchanged in [Historical-Scripts](Historical-Scripts/). They are evidence, not supported general-purpose repair commands. Fixed build numbers, literal paths, and original quirks are deliberately preserved.

| Original | Role in investigation |
|---|---|
| [collect-feedback-state.ps1](Historical-Scripts/collect-feedback-state.ps1) | Original point-in-time state collection |
| [hash-feedback-dossier.ps1](Historical-Scripts/hash-feedback-dossier.ps1) | Original dossier hash manifest; its single-quoted format string wrote literal backtick-t separators |
| [hash-payload-references.ps1](Historical-Scripts/hash-payload-references.ps1) | Original candidate/source hashing |
| [Monitor-WindowsUpdate.ps1](Historical-Scripts/Monitor-WindowsUpdate.ps1) | Original build-specific update monitor |
| [ti-copy-ecs9750.ps1](Historical-Scripts/ti-copy-ecs9750.ps1) | **Historical only.** Exceptional protected servicing-store intervention, bound to the original machine and exact recovered identities. Do not run as a generic repair, include in automatic workflows, or adapt it as a routine recovery script. |

The additionally recovered [ti-copy-result.txt](Historical-Results/ti-copy-result.txt) records an exception while retrieving process information; it does not independently establish whether the copy completed. The recorded source/destination hash comparisons are separate evidence of the outcome. [system-who.txt](Historical-Results/system-who.txt) records SYSTEM identity, not proof of the identity of the helper's child process. The files were supplied by the original investigator during the repository cleanup, not newly collected from the live machine.

See the [nested package walkthrough](../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/nested-package-walkthrough.md) and [evidence ledger](../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/evidence-ledger.md) for the original chronology, limitations and verification.

## Historical provenance and relocations

Two scripts already existed in the evidence summary. They were moved into this directory without changing their Git blob contents. Three previously omitted scripts and two result files were restored from the investigator's supplied originals. [historical-checksums.tsv](historical-checksums.tsv) records the exact sizes and SHA-256 hashes of all seven historical files. [historical-relocations.tsv](historical-relocations.tsv) maps the two moved repository paths to their new locations and records the original Git blob identifiers.

Do not rewrite the original dossier inventory, hash manifest, or captured transcripts to make them describe this later organization. Their old paths describe the original collection. Use the relocation table for the current checkout, and the [pre-consolidation revision](https://github.com/Windows-Errors/0x800F081F-CBS_E_SOURCE_MISSING/tree/a93d5c64f05e0f694ccf35a0de2f1392bb1450e2) for the old repository layout. Git attributes preserve the historical script and result bytes across checkout.

The four reusable scripts are new derivatives. They were not the scripts run during the original incident. This consolidation verifies historical bytes, repository references and portable path handling; native Windows execution of the new derivatives remains to be tested.
