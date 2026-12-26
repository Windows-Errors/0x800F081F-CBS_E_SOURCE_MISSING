# Verification checklist for future incidents

## 1. Establish the exact system and failure phase

Capture before changing state:

- Windows edition, display version, full build/UBR, underlying servicing version, architecture, installed languages, and Insider/channel context.
- User profile SID-to-path mapping only when Setup/profile migration is implicated; protect personal identifiers.
- Pending reboot/servicing state, last boot, Windows Update history, and whether failure happened during scan, download, install/stage, reboot/commit, Setup migration, or post-install health checking.
- Exact error code and first relevant CBS/WindowsUpdate/Setup lines with timestamps.
- Whether the failing operation was an LCU, SSU, FOD/capability, enablement package, repair install, or feature update. These have different dependency/source semantics.

Do not start with cache clearing, package removal, ACL changes, reset scripts, Setup reinstall, or restart. First identify the failing component and state transition.

## 2. Resolve package identity before source selection

For every missing or damaged package, capture:

- Full package identity including architecture, language, version, processor type, and package role.
- Whether CBS asks for metadata (`.mum`/catalog identity), a payload stream, a capability, a supersedence relationship, or an installable package.
- Exact target OS build and update package, plus prerequisite/checkpoint packages.
- Candidate source provenance, version/build, language, architecture, layout, and hash.

Do not infer identity from a friendly name or matching KB alone. Do not rename CABs, generate metadata, or mix component-store files from different builds.

## 3. Choose a source using supported servicing guidance

- For FOD/capability packages, use a properly formed source repository matching the OS release and language and the documented Add-Capability/feature source workflow.
- For Windows image repair, use Microsoft-supported DISM source guidance and a source that actually matches the required component/version. Record `/Source`, `/LimitAccess`, command exit code, DISM log and CBS result.
- For an MSU target, verify package instructions and dependencies; DISM Add-Package does not perform a full dependency check.
- If an exact identity is not present, the catalog/metadata is missing, or logs show a different payload format than the candidate source has, stop and gather better evidence.

## 4. Stage, reboot, and commit as separate milestones

Before a staging command:

- Confirm exact package and source paths, hashes, disk space, pending actions, rollback path, and maintenance window.
- Keep a copy of current logs and state.
- Explain what the command changes and whether reboot can be suppressed.
- Obtain user authorization for system-changing operations.

During/after staging:

- Preserve the exact command, start/end time, console output, log path, exit code, and restart-required indicator.
- Do not treat staging success as installation success.
- Pause at a reboot gate. Reboot only after the user confirms readiness and the recovery/rollback plan is understood.

After reboot:

- Confirm OS build/UBR and update history/event result.
- Check installed/staged/superseded/pending package state.
- Review CBS/DISM/Setup terminal errors and confirm no pending servicing action remains.
- Run health checks appropriate to the question: DISM CheckHealth/ScanHealth and SFC verify when requested/authorized; log exact outcome.
- If Setup migration was involved, confirm intended profile path, no unexpected suffix profile, OOBE/UpgradeComplete, and clean Panther terminal state.
- Separate successful update status from component-store health. Both must be checked independently.

## 5. Stop and report when evidence does not support the next action

Stop repeating a branch when the package identity, source content, error signature, and servicing state are unchanged. Escalate when:

- a privileged component-store write would be required;
- the exact matching package/catalog or `r\` payload is not available;
- DISM returns source-not-found/repair errors against verified candidate sources;
- profile migration failure involves SID/path conflicts or Setup rollback;
- the machine is in an ambiguous pending-reboot, rollback, or servicing state.

The handoff should state what is confirmed, what remains a hypothesis, the exact logs/files to inspect next, and which operations were not performed.

