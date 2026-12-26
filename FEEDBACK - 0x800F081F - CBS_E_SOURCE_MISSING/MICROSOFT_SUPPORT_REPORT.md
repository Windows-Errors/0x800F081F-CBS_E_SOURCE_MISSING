# Microsoft Support Report: Windows Update `0x800F0831`, DISM `0x800F0915`

## Executive summary

Windows Update repeatedly failed to apply KB5132193 (`0x800F0831`) on a Windows 11 Insider Experimental system. CBS named four missing EnterpriseClientSync Host-FOD MUM manifests at servicing version `26100.9750`. DISM RestoreHealth against the available sources repeatedly returned `0x800F0915` (`CBS_E_REPAIR_CONTENT_MISSING`), while SFC `/verifyonly` reported no integrity violations.

The decisive source was not a standalone FOD CAB or the visible top level of the target MSU. The KB5127842 checkpoint MSU for `26340.9750` contained an internal WIM; that WIM contained the four exact `.9750` MUMs CBS had requested. The checkpoint MSU SHA-1 matched captured UUP metadata, and each extracted MUM SHA-256 matched its corresponding package-store copy. After the exact manifests were staged, the separate KB5132193 target Add-Package operation succeeded and requested a restart. The authorized restart committed build `26340.10013`.

The package hunt resolved the original missing-manifest update blocker. The component-store health problem had another layer: `.1746` reverse-delta payload records remained after the first commit and the source hunts could not repair them. A later Windows Update feature-update refresh completed, and the final DISM and SFC checks were clean. The full troubleshooting process got Windows Update working again.

## System and update context

- Windows 11 Insider Experimental channel, Pro.
- Before target: display build `26340.9767`, servicing build `26100.9767`.
- Target package: KB5132193, target build `26340.10013`, servicing build `26100.10013`.
- Architecture/language identities requested by CBS: amd64 neutral, amd64 en-US, wow64 neutral, wow64 en-US.
- Initial error: Windows Update/CBS `0x800F0831`.
- Repeated tested-source result: DISM RestoreHealth `0x800F0915`.

## Failure and recovery timeline

1. **Months of symptoms and workarounds.** Feature updates were brute-forced through while cumulative updates were skipped. Work Folders had been removed during the troubleshooting history, but that did not resolve the servicing failure. Some updates installed while DISM continued to report a repairable store.
2. **CBS exposed the dependency.** The KB5132193 transaction failed before profile migration. CBS named four direct Host-FOD `.9750` MUM identities.
3. **Initial source options did not contain the requested files in the required form.** Standalone FOD material contained related packages at other versions. MUMX ESD/`collection.mumx` held package references but was not accepted as a CBS source. Applying the entire KB5127842 checkpoint MSU online did not satisfy the four missing identities.
4. **Nested source discovery.** The KB5127842 checkpoint MSU was opened with 7-Zip. Its internal WIM contained the four exact `.9750` MUMs. Extracted files were hashed and matched to their package-store counterparts.
5. **Target staging and commit.** Following the exceptional, authorized metadata staging step, the separate KB5132193 Add-Package operation returned exit 0 and `Reboot required=yes`. The authorized reboot committed build `26340.10013`.
6. **Separate component-store payload problem.** Post-boot scans reported `.1746` CSI payload corruption. Tested RestoreHealth sources returned `0x800F0915`; the KB5122055 source had `.1746 f\` streams but lacked the needed `.1746 r\` streams.
7. **Final update success and health.** A later Windows Update feature-update refresh succeeded. The final DISM CheckHealth/ScanHealth and SFC verification were clean. Event 19 RecordId 503 records success at 2026-11-20 06:33:54 system time; Setup Event 1014 RecordId 6 records zero corruption at 08:45:57.

## Exact package roles

| Package/container | Role in investigation | Result |
|---|---|---|
| KB5127842, checkpoint `26340.9750` MSU | Source container | Internal WIM held four direct `.9750` MUMs |
| KB5127842 `.mumx.esd` / `collection.mumx` | Metadata/reference lane | Exposed version/package references; did not supply loose MUMs or work as CBS source |
| KB5127842 internal WIM | Nested package-file lane | Contained the four requested Host-FOD MUMs; searched WIM paths did not contain matching direct Host-FOD CAT files |
| KB5132193 MSU | Target LCU/update | Staged only after metadata files were present; committed after reboot |
| KB5122055 PSF/CIX | Later `.1746` source candidate | Had forward `f\` streams, lacked required reverse `r\` entries; RestoreHealth remained `0x800F0915` |

## DISM and SFC observations

- DISM ScanHealth could exit successfully while the output still stated “The component store is repairable.” Read terminal health text and corruption counts, not exit code alone.
- SFC `/verifyonly` reported no integrity violations while DISM found missing component-store content. The checks were not contradictory; they covered different servicing state.
- The exact ISO RestoreHealth test used `/LimitAccess` and still returned `0x800F0915`; that failed source lookup did not depend on HTTPS or TLS.
- The initial post-boot scan recorded six items; later scans recorded two then three `.1746` CSI payloads; final post-refresh health was zero. The target LCU success and later clean health are both observed; the exact individual operation that cleared the residual `.1746` records is not isolated.
- The cache-purge batch reported `query.exe user Owner` / “No User exists for Owner” and stopped before deletion. Cache deletion did not produce the update success.

## Questions for Microsoft

1. Why did CBS require the four direct EnterpriseClientSync Host-FOD `26100.9750` manifests while servicing KB5132193 on this build, and why were they absent from the normal source paths available to Windows Update/DISM?
2. Is a checkpoint MSU's internal WIM an expected source location for these Host-FOD manifests, and is there a supported servicing method when the exact MUM exists but a matching direct CAT is absent from that WIM path?
3. What supported source should DISM use to restore the identified `26100.1746` reverse-delta resources when the image is on servicing build `26100.10013` and the available KB5122055 CIX exposes only forward `f\` streams?
4. What servicing transition explains the final clean DISM state after the later Windows Update feature-update refresh?
5. Are there known issues in this Insider build involving missing checkpoint FOD metadata, `0x800F0831`, or RestoreHealth `0x800F0915` with exact-build ISO sources?

## Evidence and attachment handling

See [`EVIDENCE_INDEX.md`](EVIDENCE_INDEX.md) for exact local paths, logs, and event records. The documentation bundle contains no multi-gigabyte MSU/WIM payloads and does not include the 35.66 GB source dossier. The source payload paths and verified sizes/hashes are documented so Microsoft can request a specific artifact if needed.

The protected-store MUM staging used a temporary TrustedInstaller-token helper after Administrator and SYSTEM copies returned Access Denied. It is documented as an exceptional historical action, not recommended as a general procedure. No live payload replacement, ResetBase, or package removal was used to repair the later `.1746` records.
