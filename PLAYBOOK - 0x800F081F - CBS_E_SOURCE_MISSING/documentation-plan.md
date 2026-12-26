# Documentation plan of attack

## Objective

Turn the 2026 EnterpriseClientSync recovery evidence into a reproducible, highly specific public-facing runbook and a portable Codex plugin/skill, while preserving the source evidence trail and omitting low-value repeated experiments.

The original case folder is the evidence source. Keep documentation work in this separate playbook directory. Do not rewrite the evidence archive or use it as a scratch/output directory.

## Workstreams and gates

| Workstream | Inputs | Deliverable | Completion gate |
|---|---|---|---|
| 1. Inventory | Recursive archive inventory; file sizes, extensions, mtime, folder map; original collection manifest | `docs/archive-inventory.md`, inventory summary and coverage gap | Current total and stale manifest discrepancy recorded; payloads distinguished from logs/notes; older hash list path/length coverage reconciled without claiming hashes revalidated. |
| 2. Timeline reconstruction | Relevant Codex transcripts; CBS/DISM/WU/Panther logs; event records; package inventory; follow-up probes | `incident-reconstruction.md` and evidence ledger | Every major phase has timestamp, action, result, and separate causal status. |
| 3. Nested package walkthrough | Outer MSU listing; internal WIM listing; exact MUM members; hashes; target retry command/log | `nested-package-walkthrough.md` | Shows full package/container tree, version roles, architecture/language map, exact read-only extraction commands, hashes, source caveats, stage/commit distinction. |
| 4. Dead ends and stop rules | Failed FOD/CAB/Add-Capability routes; failed source hunts; access-denied attempts; cache batch error | `branch-map.md` | Each branch has hypothesis, observed outcome, interpretation, and reuse/stop rule; repeated identical attempts condensed. |
| 5. Reusable operator workflow | Microsoft servicing docs plus case evidence | `verification-checklist.md` and skill | Read-only triage precedes changes; exact identity/provenance, authorization, reboot gate, and post-boot verification are actionable. |
| 6. Plugin packaging | Current official Agent Plugin/Codex docs | Root manifest, compatibility manifest, `AGENTS.md`, Skill and docs | Portable manifest and compatibility overlay match current official structure; plugin scope/limitations explicit. |
| 7. Evidence reconciliation | Raw named logs/transcripts versus summary claims; current archive versus hash manifest | Revised evidence ledger and version notes | Major claims have stable source filenames/record locations; unresolved facts remain visibly unresolved. |
| 8. Submission package | Narrative, technical docs, evidence index, Codex skill/plugin files | Compact Microsoft/Feedback Hub documentation bundle | Preserve exact useful system paths and commands; include selected supporting excerpts/indexes; exclude multi-GB update payloads and active signed URLs/tokens. |

## Completed work

- Built a recursive read-only snapshot: 3,355 files, 341 directories, 35.66 GB decimal; mapped root folders, extension/byte profile, largest payloads, timestamp boundaries, and stale collection metadata.
- Reconciled all 1,215 rows in the old hash manifest against current paths and lengths; recorded its literal-delimiter format defect and the 2,140-file coverage gap without claiming stored SHA-256 values were recalculated.
- Reconstructed initial CBS missing Host-FOD identities, nested KB5127842 checkpoint MSU > internal WIM > four MUM path, separate KB5132193 target LCU, staging/reboot/commit, and the historical privileged copy as an exception only.
- Added source-container and FOD branch outcomes, false-success interpretation, residual `.1746` source failures, distinct Nov 6 and Nov 20 profile rollback evidence, cache batch failure, later WU success, and explicit causal limits.
- Added an evidence ledger with raw H: log line anchors, external follow-up record references, local/UTC distinctions, Windows Event record IDs, and source-provenance limitations.
- Mapped each archived RestoreHealth/ScanHealth run in folders 11-16 to its command, source, terminal result, reboot status, and selected log lines; kept the separate outside-archive KB5122055 Add-Package test distinct.
- Drafted `AGENTS.md`, the skill, root plugin manifest, Codex compatibility manifest, archive map, timeline, nested walkthrough, branch map, verification checklist, and Microsoft/OpenAI source register. Added autonomous local evidence collection guidance and explicit authorization carry-forward behavior without weakening restart or protected-store gates.
- Rewrote the README into the requested five-part public narrative: months of failures and skipped CUs; missing manifests; DISM source failures despite clean SFC; the full-day nested-package search; and the KB5127842 WIM to .9750 MUM to KB5132193 breakthrough. The direct causal link from exact MUM staging to the original target LCU staging/commit is stated firmly, while later .1746 residual health and final clean checks remain in sequence.
- Reviewed the current official Microsoft servicing and OpenAI plugin/skill sources. The plugin is currently instruction/reference-only; no system-repair script or MCP server is packaged.

## Submission package prepared

- Created `submission/MICROSOFT_SUPPORT_REPORT.md` with the full incident chronology, system/build context, package-role matrix, DISM/SFC evidence, Microsoft questions, and selected-attachment guidance.
- Created `submission/FEEDBACK_HUB_SUBMISSION.md` as a paste-ready concise report and `submission/EVIDENCE_INDEX.md` with exact local paths, log lines, event record IDs, package sizes/hashes, and the boundary between the H: archive and follow-up evidence.
- Added `docs/AI-to-AI-technical-directive.md` with the observed curl transfer record and HTTPS/TLS boundary, exact 7-Zip/DISM/PowerShell package inspection commands, nested container walkthrough, and explicit stop rules.
- Revised the README into the requested five-part first-person story. Useful system/workbench paths remain in support material; expiring signed URLs, credentials, the 35.66 GB dossier, and multi-gigabyte package payloads are excluded.
- Packaged all 18 documentation, skill, plugin, and submission files locally in `H:\WindowsUpdate-EnterpriseClientSync-Documentation-Bundle-2026-11-24.zip`. The source files total under 140 KB; the compressed ZIP is about 61 KB. The ZIP has no payload archive or update package files. It was not uploaded.
- Relative Markdown links resolve, required skill/plugin/submission entries are present in the archive, and the skill-authoring `quick_validate.py` reports `Skill is valid!`. No plugin installation or Windows servicing operation was run.

## Remaining limits (not blockers for this documentation bundle)

1. The 3,355-file archive was inventoried comprehensively by path and aggregate metadata, but the evidence analysis was selective and claim-driven rather than line-by-line review of every artifact.
2. The observed DISM health count changed from six records to two and then three `.1746` payload records before the final zero-corruption result. The exact reason for the intermediate count changes and the specific later operation that cleared the residual records remain unresolved.
3. The plugin is instruction/reference-only. It does not execute repairs or include a collector. A future automation release needs a defined read-only input/output schema, supported build scope, and command behavior.
4. This work prepared local submission documents only. The user will attach the compact report and selected logs to Microsoft/Feedback Hub; nothing has been submitted externally.
## Exclusion rule for wasted effort

Keep a failed experiment only when it teaches a reusable diagnostic boundary or stop rule. Summarize repeated source variants by source class and common failure signature. Exclude failed privilege escalation flailing, repeated copies with no new package identity evidence, and repeated unchanged source attempts from the happy path. Retain enough detail in the evidence ledger to audit what happened.

## Release boundary

A later release review must distinguish:

- documented procedure from incident-only forensic workaround;
- a source discovery from package installation;
- stage success from reboot commit;
- successful update from clean servicing health;
- chronology from demonstrated causation;
- current machine state from a historical timestamped snapshot.

The plugin's current scope is instruction/reference only. Add a read-only collection script or MCP server only after its input/output schema, supported Windows versions, and command set are specified and reviewed. Preserve useful paths and technical detail; never bundle expiring signed URLs, tokens, or payloads that are unnecessary to reproduce the finding. The compact documentation bundle is prepared locally for the user to submit; this task did not upload it.













