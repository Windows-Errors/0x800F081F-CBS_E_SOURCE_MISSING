# Feedback Hub submission draft

## Title

Windows Update fails with `0x800F0831`; DISM RestoreHealth cannot find source (`0x800F0915`)

## Category

Windows Update > Download and install updates (select the closest current category in Feedback Hub)

## Device

Windows 11 Insider Experimental, Pro; build `26340.9767` / servicing build `26100.9767` at failure. The target was KB5132193 for build `26340.10013` / servicing build `26100.10013`.

## Description

For months, Windows Update would not reliably install cumulative updates. Feature updates were forced through as workarounds while cumulative updates were skipped. Some updates installed, but DISM continued to report a repairable component store. `sfc /verifyonly` reported no integrity violations.

The KB5132193 attempt failed with `0x800F0831`. CBS named four missing EnterpriseClientSync Host-FOD MUM manifests at `10.0.26100.9750` (amd64 neutral, amd64 en-US, wow64 neutral, wow64 en-US). DISM RestoreHealth repeatedly returned `0x800F0915` (`CBS_E_REPAIR_CONTENT_MISSING`) using the tested matching image, Features on Demand, package, and reverse-delta sources.

The breakthrough was found by opening checkpoint MSU KB5127842 (`26340.9750`) with 7-Zip. Its internal WIM contained the exact four MUMs CBS requested. After those manifests were staged, the separate KB5132193 Add-Package operation succeeded and requested a reboot. The reboot committed build `26340.10013`. Separate `.1746` reverse-delta corruption remained after that first commit; a later Windows Update feature-update refresh completed, and final DISM/SFC health checks were clean.

## Steps observed

1. Start on Windows 11 Insider Experimental build `26340.9767` / servicing build `26100.9767`.
2. Windows Update attempts KB5132193 and fails with `0x800F0831`.
3. Inspect CBS; it identifies the four missing direct Host-FOD `.9750` MUM identities.
4. Run DISM ScanHealth/RestoreHealth with available matching sources; DISM reports repairable state and RestoreHealth returns `0x800F0915`.
5. Run SFC `/verifyonly`; it reports no integrity violations.
6. Inspect checkpoint MSU KB5127842; extract its internal WIM; find and hash the four exact MUMs.
7. After the exact metadata is staged, run the separate KB5132193 online Add-Package operation with `/NoRestart`; it succeeds and requests reboot.
8. Reboot; KB5132193 commits. Continue health/source investigation; the later Windows Update refresh succeeds and final DISM/SFC checks are clean.

## Expected result

Windows Update should resolve or obtain the exact package dependencies required by the LCU, and DISM should have access to matching repair content for the component store. The user should not have to manually discover the needed version inside nested update containers.

## Actual result

The exact `.9750` dependency was missing from the normal available source paths. DISM RestoreHealth could not find the tested repair content, while SFC remained clean. Recovery required identifying the checkpoint MSU's internal WIM and the exact four manifests. This report records the successful recovery path and the separate residual `.1746` payload phase.

## Requested investigation

- Why was KB5132193 blocked on four direct Host-FOD `.9750` manifests that were present in the internal WIM of the preceding KB5127842 checkpoint MSU?
- What supported source and servicing workflow should DISM use when exact CBS-requested metadata or reverse-delta content is missing from normal sources?
- Is this dependency/source behavior known for this Insider build family?

## Attachments to select

Attach the small CBS/DISM excerpts and Windows Update event records listed in [`EVIDENCE_INDEX.md`](EVIDENCE_INDEX.md). Do not attach the entire 35.66 GB dossier or multi-gigabyte MSU/WIM payloads unless Microsoft requests a specific file.
