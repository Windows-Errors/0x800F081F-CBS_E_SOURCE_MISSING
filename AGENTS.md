# Windows Update Recovery Playbook

This workspace turns the EnterpriseClientSync recovery investigation into a reusable, evidence-led playbook and Codex skill plugin.

## Available skill

Load the `windows-update-recovery` skill for Windows Update, CBS, DISM, Features on Demand, component-store, servicing-source, Setup rollback, and evidence reconstruction workflows.

## Investigation scripts

Use the root [SCRIPTS directory](SCRIPTS/README.md) for portable read-only evidence collection, hashing, and monitoring. Preserve the historical scripts, results, and original dossier manifests; consult the relocation map for moved files. Historical privileged helpers are evidence only and must not be run by the plugin.

## Documentation guardrails

- Treat `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19` as evidence. Do not edit, rename, deduplicate, or clean it as part of this work.
- Keep incident observations separate from generally supported Windows servicing guidance. Label each claim as observed, reported, documented, inferred, or unresolved.
- Preserve paths, timestamps/time zones, exit codes, hashes, package identities, and before/after state for consequential steps.
- Separate source discovery, metadata staging, target LCU staging, reboot/commit, Setup migration, and post-boot validation.
- A zero DISM exit code before reboot is not proof of commit or clean component-store health.
- Do not repeat a failed source experiment unless source content, exact package identity, or servicing state materially changes.
- Treat direct writes to `C:\Windows\Servicing\Packages`, TrustedInstaller-token use, cache deletion, package removal, Setup/Recovery reinstall, and restart as high-impact. Diagnose first; get explicit operator authorization for each applicable mutation.
- Do not turn this incident's TrustedInstaller-token copy into a generic repair recipe.
- Do not credit the cache purge for success: its payload stopped before deletion and the named files remained before the later successful event.
- Do not infer causality from chronology. Report what is proven, inferred, and unresolved.
- Retain useful Windows and workbench paths in support-facing documentation. Exclude credentials, expiring signed URLs, and unrelated personal identifiers; the compact bundle must not copy the full evidence archive or multi-gigabyte payloads.

## Autonomy and authorization

- When a repair is requested, gather local read-only facts yourself before asking the operator for details. Do not ask for build, edition, architecture, language, package state, or log paths if the machine/evidence can establish them.
- Treat explicit authorization for a scoped action in the current task as persistent; do not ask again before repeating the same approved scope. Do not infer authorization for a different mutation, destructive cleanup, package removal, direct protected-store write, or restart.
- If restart was explicitly included in the requested/approved plan or a preapproved maintenance policy, proceed to the restart gate and report it. Otherwise stop after staging and present the exact reboot requirement and verification plan once.
- Do not wait for the operator to interpret raw logs when the available tools can extract the exact result. Show concise findings, evidence locations, state changes, uncertainty, and the next action.
- For any unapproved high-impact action, prepare its exact scope, expected state change, rollback limits, and evidence first; then ask one focused approval question. Keep read-only analysis moving while approval is pending.

## Common workflow

1. Collect and classify read-only evidence using the skill.
2. Match complete package identity to a trusted source; use `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/nested-package-walkthrough.md` only when nested MSU/WIM contents are relevant.
3. Separate staging, restart, commit, and health verification.
4. Use `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/branch-map.md` to avoid repeating unchanged failed experiments.
5. Report actual execution and remaining uncertainty, plus one concrete next step.

## Evidence labels

- **Observed**: directly present in a preserved log, event, transcript, hash, or file.
- **Reported**: stated by the operator but not independently backed by a preserved artifact.
- **Documented**: supported by current Microsoft or platform primary-source documentation.
- **Inferred**: best explanation of observed facts; note plausible alternatives.
- **Unresolved**: evidence is insufficient to decide.

## Reference map

- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/documentation-plan.md` - audit and publication gates
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/archive-inventory.md` - current snapshot size, folder roles, payload profile, and inventory limits
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/incident-reconstruction.md` - incident phases and final state
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/nested-package-walkthrough.md` - exact `.9750` nested source path
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/branch-map.md` - useful findings, dead ends, stop rules
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/evidence-ledger.md` - provenance and confidence
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/verification-checklist.md` - reusable gates and verification
- `PLAYBOOK - 0x800F081F - CBS_E_SOURCE_MISSING/source-register.md` - primary vendor/platform sources

This playbook and plugin are first drafts. They do not claim line-by-line review of all 3,355 archive files; see the evidence ledger for remaining reconciliation.








