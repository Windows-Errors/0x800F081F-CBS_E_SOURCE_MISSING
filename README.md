# 0x800F081F – CBS_E_SOURCE_MISSING

![Windows Errors — 0x800F081F CBS_E_SOURCE_MISSING](header.jpg)

**Windows servicing, missing repair sources, package dependencies, and component-store recovery.**

`0x800F081F` (`CBS_E_SOURCE_MISSING`) means Component-Based Servicing (CBS) could not locate the source for a required package or file. The named update is not necessarily the missing item: investigate the exact package or component identity, version, architecture, and language that CBS cannot resolve before choosing a repair source. An update that installs after removing an optional feature does not, by itself, establish that the original missing source was repaired or that the component store is healthy.

## Start here

- [PowerShell scripts](SCRIPTS/README.md) — recovered original scripts, recorded results, and portable evidence-collection, hashing, and update-monitoring tools.
- [Diagnostic playbook](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/AI-to-AI-technical-directive.md) — evidence-driven workflow for investigating servicing failures, including nested package sources.
- [Branch map](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/branch-map.md) — source classes, failed approaches, and when to change direction.
- [Verification checklist](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/verification-checklist.md) — distinguish staging, reboot commit, and component-store health.
- [Evidence dossier](EVIDENCE%20-%200x800F081F%20%E2%80%93%20CBS_E_SOURCE_MISSING/00-summary/README-START-HERE.md) and [additional logs and evidence](Logs-and-Evidence/) — preserved primary evidence for the case study.
- [Microsoft and platform references](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/source-register.md) — source documentation.

**Case study:** The investigation below concerns the related Windows Update error `0x800F0831` and DISM error `0x800F0915`. It illustrates a missing-dependency and repair-source diagnosis applicable to `0x800F081F`, but is not a claim that every instance has the same root cause or requires the same package-level intervention.

A Windows 11 update kept failing, DISM repeatedly said its repair source was missing, and SFC kept coming back clean. After months of workarounds and a day spent downloading and opening update packages one by one, the breakthrough was a set of four exact package manifests nested inside a checkpoint update.

**Submission bundle:** [Microsoft support report](FEEDBACK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/MICROSOFT_SUPPORT_REPORT.md) | [Feedback Hub draft](FEEDBACK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/FEEDBACK_HUB_SUBMISSION.md) | [Evidence index](FEEDBACK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/EVIDENCE_INDEX.md) | [AI-to-AI technical directive](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/AI-to-AI-technical-directive.md) | [Package contents](FEEDBACK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/SUBMISSION_CONTENTS.md)

## 1. Introduction: months of updates going nowhere

For months I was trying to get Windows Update working again. Feature updates could be brute-forced through, but cumulative updates were skipped along the way. A machine can reach a newer build and still have a damaged component store underneath; that is exactly the trap I was in.

I had already removed Work Folders while chasing the problem. That was part of the long troubleshooting history, but it did not reveal the real blocker. The answer was buried in package metadata that CBS needed before it would let the target cumulative update proceed.

I worked through the usual repair paths and the package sources available to me. If you have been watching updates fail, trying repair installs, seeing a clean SFC result, and still getting nowhere with DISM, this is the story of the trail that finally broke the deadlock.

## 2. The update failures: symptoms first, missing manifests later

The visible failure was Windows Update error `0x800F0831` during KB5132193. At first, the issue looked like another broken update after months of missed cumulative updates and forced feature-update workarounds. Work Folders had also been removed during earlier troubleshooting, which made the history harder to read.

The decisive CBS evidence eventually named four missing EnterpriseClientSync Host-FOD package manifests at version `26100.9750`: amd64 neutral, amd64 en-US, wow64 neutral, and wow64 en-US. Until those identities appeared in the logs, it was not obvious which package family or which version CBS was asking for.

Some updates did install, but they did not restore the component store. DISM continued to report corruption and a repairable store. A feature update completing was not enough to show that the cumulative update dependency chain or component store had healed.

## 3. DISM said it could not find the repair source; SFC was still clean

DISM's `RestoreHealth` attempts repeatedly ended with `0x800F0915` (`CBS_E_REPAIR_CONTENT_MISSING`) against the sources we tested. We tried Windows image sources, Features on Demand material, package-derived sources, and reverse-delta content. DISM could finish a scan successfully while still reporting that the component store was repairable or that it could not find the needed content.

Meanwhile, `sfc /verifyonly` reported no integrity violations. Those results were confusing until we treated them as separate checks: SFC was clean, but DISM still found component-store records it could not repair from the sources at hand. The clean SFC result did not mean the Windows servicing store was healthy.

That mismatch is why this took so long. The ordinary repair source was not enough. The source had to contain the exact identities and content CBS was requesting.

## 4. The package hunt: download it, open it, check what is really inside

Once CBS had named the missing `.9750` manifests, the search became a full-day needle-in-a-haystack hunt. I downloaded update candidates, inspected their package contents, compared versions and architecture/language variants, and moved on when they contained the wrong version or only a reference to the content. Some candidates contained partial servicing data: for example, a package could include forward-delta (`f\`) streams while CBS needed reverse-delta (`r\`) content. A familiar filename or a successful extraction was not enough; the exact package identity and stream had to match.

The standard Features on Demand repository exposed packages at other versions, not the direct `.9750` identities CBS needed. The MUMX ESD contained useful package references, but it did not expose those manifests as loose package files or work as a CBS source. Submitting the full KB5127842 checkpoint MSU to DISM also failed to satisfy the missing identities. Other candidate containers and RestoreHealth source layouts failed for the same basic reason: the exact content CBS asked for was not available in the form it needed.

The breakthrough came from opening KB5127842 as a container instead of treating it as a ready-made repair package. The checkpoint MSU held an internal WIM. That WIM held all four exact `.9750` MUMs. The package was nested, and its layers had different jobs: the MUMX lane indexed package versions; the WIM lane held the files; neither meant that the outer checkpoint MSU was the target LCU.

## 5. The needle in the haystack: the nested-version walkthrough

Here is the five-step chain that broke the update deadlock:

1. **CBS named the targets.** The missing items were four direct EnterpriseClientSync Host-FOD MUMs at `26100.9750`, across amd64/wow64 and neutral/en-US.
2. **The standalone FOD source was the wrong version.** It exposed related packages, but not those four direct `.9750` identities. Similar package names and build families were not interchangeable.
3. **The checkpoint MSU was opened layer by layer.** KB5127842 was the `26340.9750` checkpoint source container. Its MUMX ESD provided references; the internal WIM contained the exact four MUM files. Other update containers we inspected did not necessarily carry the full payload needed for the specific repair.
4. **The contents were matched.** The checkpoint MSU's SHA-1 matched its captured UUP metadata. Each extracted MUM's SHA-256 matched the corresponding package-store copy. Those matches let us identify the exact files CBS had been asking for.
5. **The target LCU then staged and committed.** Administrator and SYSTEM copy attempts were denied by the protected servicing store. In this case, the four matched MUMs were staged through a temporary helper using the live TrustedInstaller token. That was an exceptional, tightly scoped intervention, not a routine Windows Update fix. After the manifests were staged, KB5132193's separate `/Online /Add-Package /NoRestart` operation returned success and requested a restart. After the authorized reboot, the machine committed build `26340.10013`. That was the turning point for the original `0x800F0831` blocker.

The checkpoint WIM had the four required MUM manifests, not matching direct Host-FOD catalog files or every damaged component payload. It was enough to bridge the metadata gap, but it was not a complete standalone FOD repair package. DISM still found separate `.1746` reverse-delta problems after the target update committed, and the tested RestoreHealth sources could not repair those files. The investigation continued. A later Windows Update feature-update refresh succeeded, and the final DISM and SFC checks were clean. The full troubleshooting process got Windows Update working again: the nested-package find broke the original missing-manifest deadlock, and the later servicing work completed the recovery.

For the exact archive commands, four-identity table, hashes, and package-layer diagram, see the [nested-package walkthrough](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/nested-package-walkthrough.md). The [branch map](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/branch-map.md) explains which avenues failed and which ones should not be repeated unchanged. The [verification checklist](PLAYBOOK%20-%200x800F081F%20-%20CBS_E_SOURCE_MISSING/verification-checklist.md) separates staging, reboot commit, update success, and final health checks.

The reusable agent workflow is in the [Windows Update Recovery skill](skills/windows-update-recovery/SKILL.md); it turns the case into a read-only-first diagnostic and recovery process.
