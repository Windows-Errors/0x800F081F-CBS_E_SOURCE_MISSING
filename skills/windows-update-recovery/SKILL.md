---
name: windows-update-recovery
description: Use when diagnosing or repairing Windows Update, CBS, DISM, Features on Demand, component-store corruption, servicing source failures, or Windows Setup update rollbacks; guides evidence collection, exact package/source matching, staged recovery, and post-reboot verification.
metadata:
  version: "0.1.0"
---

# Windows Update Recovery

## Overview

Use an evidence-first workflow to identify which servicing phase failed, match the exact package identity to a valid source, select the narrowest supported recovery action, and prove the post-reboot result. Keep the incident's exceptional MUM staging route as a case study; do not copy it into a new machine's live servicing store as a default action.

For this repository's portable read-only collection, hashing, and monitoring tools, see [SCRIPTS](../../SCRIPTS/README.md). Historical helpers are evidence only; do not execute them. When the skill is installed separately, use its corresponding error repository to locate these tools rather than assuming this relative checkout path exists.

## When to Use

- Windows Update or an LCU fails with a CBS package/dependency error.
- DISM reports corruption or source-not-found errors.
- A Features on Demand or capability install is missing a package/source.
- Windows Setup/Recovery rolls back during an update or profile migration.
- An update stages successfully but the result after restart is unclear.
- A user asks to reconstruct an update repair from logs, transcripts, payloads, or a large evidence folder.

## Autonomy and permission handling

- Collect facts from the machine, archived logs, and package metadata before asking for information. Ask only for facts that cannot be safely discovered or for a decision the operator must make.
- Carry forward explicit authorization for the same scoped action. Do not repeat approval questions that were already answered. A general request to “fix Windows Update” is not, by itself, authorization to remove packages, delete profile data, write to the protected component store, run Setup Recovery, or restart.
- If the user or maintenance policy explicitly authorized a particular reboot, use the required gate and perform it without asking again. If no restart approval exists, stop after recording `restart required` and give the exact expected effect and verification plan.
- Use available PowerShell, DISM, CBS, Event Log, package, and file-inspection tools to do read-only collection autonomously. Never ask the user to manually find values that local evidence can provide.
- Before an action that lacks authorization, complete the read-only investigation, compute the exact scope, record expected changes and rollback limits, and then ask one focused approval question. Continue independent evidence work while waiting.

## Workflow

### 1. Read-only triage first

Establish edition, build/UBR, underlying servicing version, architecture, languages, update identity, pending reboot state, and exact failure phase. Collect the relevant Windows Update, CBS/DISM, and Panther logs before repair. Preserve original files and hashes. Keep exact system paths needed to reproduce the diagnosis. Exclude credentials, expiring signed URLs, and unrelated personal identifiers from shared output.

Classify the phase before interpreting the code:

| Signal | Starting interpretation | Next evidence |
|---|---|---|
| `0x800F0831` | CBS could not resolve required package metadata/dependency in the observed case. The code alone is not a full diagnosis. | CBS missing package identity, architecture/language/version, applicable KB and servicing stack state. |
| `0x800F0915` | A tested DISM repair source did not satisfy the required component in the observed case. | Full DISM/CBS source-resolution messages; exact component identity and source contents. |
| `0x800707E7 / 0x3000D` | In the case study, Windows Setup rolled back during Migrate Data with a profile suffix mismatch. | Panther First Boot/Migrate Data logs, SID-to-profile mapping, intended profile path, rollback state. |

Do not treat these mappings as universal definitions. The phase and detailed log context control the next action.

### Read-only collection minimum

Use the narrowest read-only queries needed to establish:

- Windows edition, display/build/UBR, underlying servicing build, architecture, install languages, boot/pending state.
- Update KB and package identities, including architecture, language, version, role, and current Installed/Staged/Superseded/Pending state.
- Windows Update event/result, full CBS/DISM failure context, and Setup phase if rollback occurred.
- Source candidate publisher, build, architecture, languages, repository layout, package member listing, exact required files, size, and hash.

Preserve the original logs and source packages. Write new logs/reports to a separate evidence directory. Record the local timezone and UTC offset; do not merge timestamps with unknown time bases.

### 2. Match exact package identity and source

Record the complete package identity: architecture, language, version/build, package role, and metadata/payload filenames. Distinguish a capability from an installable package and a metadata MUM from a catalog or payload stream. Verify the source publisher, build, architecture, language, repository layout, file size, hash, and exact package member listing.

For FOD/capability work, follow Microsoft's supported repository/Add-Capability guidance. For image repair, use a source that matches the target's required components. For MSU servicing, check package-specific prerequisites; `Add-Package` is not a complete dependency validator. If the exact identity is absent, stop and obtain a better source.

### 3. Use the case study only when it matches

Read [the nested package walkthrough](../../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/nested-package-walkthrough.md) when investigating a combined MSU containing an internal WIM. It documents the KB5127842 -> internal WIM -> four `.9750` Host-FOD MUM chain and how those metadata files were distinguished from the KB5132193 target LCU.

The case's direct write to `C:\Windows\Servicing\Packages` required a temporary TrustedInstaller-token helper after both Administrator and SYSTEM copies failed. This operation crosses a protected servicing boundary. Do not run, generate, or recommend a similar helper as a routine repair. If a proposed fix needs direct store writes, stop at read-only evidence, explain the risk and missing supported path, and request explicit authorization or escalate to Microsoft support.

### 4. Stage and reboot as explicit milestones

For any authorized servicing operation, record the exact command, target path/hash, source, log path, account context, start/end time, exit code, and restart-required status. Keep `/NoRestart` or equivalent controls where supported, but understand they postpone the restart rather than complete servicing. Before an actual restart, summarize the expected change and recovery path. If the exact restart was explicitly authorized already, proceed without asking again; otherwise stop before restarting and request approval once.

A zero exit code can mean the package was accepted/staged; it does not establish that it committed after reboot or that the component store is healthy.

### 5. Verify independently after reboot

Confirm build/UBR and Windows Update success event; installed, staged, superseded, and pending package state; CBS/DISM terminal status; and Setup/Panther completion if Setup ran. Use DISM CheckHealth/ScanHealth and SFC verification when relevant. If migration was involved, verify intended profile path, OOBE/UpgradeComplete, and absence of a new suffix profile.

Report update success and component-store health as separate findings. State clearly what did not run. Never claim a repair step caused success unless evidence supports the link.

### 6. Stop repeating unchanged failures

Read [the branch map](../../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/branch-map.md). Record tested source classes and result once. Retry only if source identity/content, package identity, or servicing state materially changes. The case's three `.1746` `r\` source hunts did not repair those records; the later successful Windows Update refresh and clean health probe occurred separately.

## Required handoff

Return:

1. System/build and failure phase.
2. Exact observed errors with log paths and timestamps.
3. Package/source identity and provenance evidence.
4. Actions actually performed, operator authorization, exit codes, reboot state, and files changed.
5. Post-reboot update state and health results.
6. Confirmed facts, inference, unresolved causality, and the single best next step.

Read [incident reconstruction](../../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/incident-reconstruction.md), [evidence ledger](../../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/evidence-ledger.md), and [verification checklist](../../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/verification-checklist.md) as applicable. Microsoft's primary references are in [source register](../../PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/source-register.md).





