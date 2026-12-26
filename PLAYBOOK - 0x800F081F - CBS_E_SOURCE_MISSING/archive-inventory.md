# Archive inventory and evidence map

## Snapshot

Read-only recursive inventory of `H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19`, captured 2026-11-24. It enumerated 3,355 files in 341 directories totaling 35,661,574,122 bytes (35.66 decimal GB / 33.22 GiB). The root-level file rows below sum to that byte total. This is an inventory snapshot, not an integrity validation of every payload.

`00-summary/collection-metadata.txt` reports an earlier 1,218-file / 3,655,054,266-byte collection. It is stale relative to the current tree and does not describe the full archive now present.


The inventory describes the original dossier, not the reorganized GitHub checkout. Two original scripts were later relocated without changing their contents. See the [historical provenance and relocation map](../SCRIPTS/README.md#historical-provenance-and-relocations); the original inventory and hash manifests remain unchanged.

## Top-level structure

| Folder | Files | Bytes | GiB | What it contains / role |
|---|---:|---:|---:|---|
| `WindowsUpdate` | 2,107 | 32,005,191,185 | 29.81 | Largest payload/workbench area: UUP/MSU/CAB/FOD repositories, package and MUMX containers, expanded content, source trials, and overflow copies. |
| `03-panther-setup-logs` | 587 | 1,913,554,751 | 1.78 | Mixed-time Windows Setup/Panther/Migration evidence; the large NewOs `setupact.log` records a Nov 6 rollback. |
| `04-package-evidence` | 478 | 1,086,654,156 | 1.01 | Curated package/container listings, WIM inspections, UUP metadata, candidate MUMs, and preserved attempt logs. |
| `01-servicing-logs` | 37 | 618,810,002 | 0.58 | CBS/DISM logs; few files account for hundreds of MiB. |
| `02-windows-update-logs` | 84 | 30,097,408 | 0.03 | Windows Update ETL/trace and decoded records. |
| `06-event-logs` | 7 | 5,730,304 | <0.01 | Exported event logs. |
| `07-hashes` | 4 | 675,407 | <0.01 | Hash evidence; not a complete manifest of the current archive. |
| `10-postrestart-verification` | 5 | 163,072 | <0.01 | Post-restart state verification. |
| `05-system-state` | 21 | 143,033 | <0.01 | Captured system/package/registry state. |
| `00-summary` | 12 | 119,914 | <0.01 | Summary, timeline, collection notes and handoff scripts. |
| `11-restorehealth-E-postrestart` | 2 | 75,652 | <0.01 | One RestoreHealth source branch. |
| `12-restorehealth-1746-windowsroot` | 1 | 68,490 | <0.01 | One `.1746` source variant. |
| `13-restorehealth-1746-directroot` | 1 | 68,870 | <0.01 | One `.1746` source variant. |
| `14-post-payload-fix-scanhealth` | 2 | 76,409 | <0.01 | Follow-up scan after source work. |
| `15-restorehealth-KB5122055-wim` | 1 | 68,777 | <0.01 | KB5122055 WIM source branch. |
| `16-post-source-hunt-scanhealth` | 1 | 67,758 | <0.01 | Final source-hunt scan. |
| `08-attribution` | 2 | 5,490 | <0.01 | Source attribution notes. |
| `09-large-payload-references` | 3 | 3,444 | <0.01 | References to large payloads. |

## Byte-heavy extensions

| Extension | Files | Bytes | GiB | Reading |
|---|---:|---:|---:|---|
| `.wim` | 8 | 10,650,259,564 | 9.92 | Mix of inner servicing WIMs and larger expanded/assembled content; extension alone does not identify the role. |
| `.partial-bad-20261118-1950` | 2 | 9,864,710,392 | 9.19 | Two retained checkpoint-MSU artifacts explicitly labeled partial/bad. Same nominal length as clean checkpoint MSU copies does not prove same bytes. |
| `.msu` | 2 | 9,810,923,011 | 9.14 | Full checkpoint and target update packages. |
| `.log` | 118 | 1,718,047,897 | 1.60 | Primarily servicing and very large Setup/Panther text logs. |
| `.esd` | 8 | 1,098,271,877 | 1.02 | Image and MUMX containers. |
| `.mumx` | 6 | 824,039,199 | 0.77 | Nested update metadata containers. |
| `.cab` | 788 | 736,187,273 | 0.69 | UUP/FOD/package content. |
| `.xml` | 150 | 658,705,758 | 0.61 | Includes large migration/setup XML; many other structured records. |
| `.json` | 38 | 64,668,761 | 0.06 | Update/API metadata and evidence extracts. |
| `.etl` | 257 | 36,578,443 | 0.03 | Windows Update/ETW traces. |
| `.evtx` | 121 | 18,780,160 | 0.02 | Event log exports. |
| `.mum` | 1,135 | 5,082,953 | <0.01 | Many small manifests; high count, low storage footprint. |

This makes the storage shape clear: roughly 89.8% of bytes are under `WindowsUpdate`; most bytes are package/image artifacts rather than log files. There are over 1,100 MUM manifests but they account for only about 5 MiB. The log directory size is concentrated in a few unusually large CBS/Panther records, not thousands of independent logs.

## Largest preserved files (snapshot paths)

| Bytes | Path | Note |
|---:|---|---|
| 4,932,355,196 | `WindowsUpdate/UUP-26340.10013-EnterpriseClientSync/Windows11.0-KB5127842-x64.msu.partial-bad-20261118-1950` | Retained artifact; not used as the verified checkpoint MSU in the nested walkthrough. |
| 4,932,355,196 | `WindowsUpdate/UUP-26340.10013-EnterpriseClientSync/Windows11.0-KB5127842-x64.clean.msu` | Preserved checkpoint MSU; SHA-1 independently recalculated and matched captured UUP metadata. |
| 4,932,355,196 | `WindowsUpdate/UUP-26340.10013-EnterpriseClientSync/KB5127842-content.wim` | Large content WIM label; distinct from the 130,612,662-byte `Windows11.0-KB5127842-x64.wim` nested inside the MSU. |
| 4,932,355,196 | `WindowsUpdate/feedback-dossier-overflow-20261119/Windows11.0-KB5127842-x64.msu.partial-bad-20261118-1950` | Second retained same-length artifact; no byte-equality assertion made. |
| 4,932,355,196 | `WindowsUpdate/feedback-dossier-overflow-20261119/KB5127842-content.wim` | Second large WIM-labeled artifact; do not treat matching size/name as hash proof. |
| 4,878,567,815 | `WindowsUpdate/UUP-26340.10013-EnterpriseClientSync/Windows11.0-KB5132193-x64.msu` | Target update package. |
| 1,028,941,521 | `03-panther-setup-logs/Windows-Panther/NewOs/Panther/setupact.log` | Large Setup log. |
| 505,965,545 | `03-panther-setup-logs/Windows-Panther/NewOs/Panther/MigLog.xml` | Large migration log. |
| 411,796,393 | `WindowsUpdate/UUP-25H2-Dev-lineage/26340.10013/Windows11.0-KB5136255-x64.cab` | Related update payload; not the KB5132193 target. |
| 231,700,739 | `01-servicing-logs/CBS/CbsPersist_20261119141008.log` | Very large CBS log. |

The four equal-length checkpoint-named files above are not established duplicates. Preserve them unless a separate hash-based retention decision is authorized. `KB5127842-content.wim` is not the 130 MB internal WIM used to identify the four MUMs; readers must use the exact nested member path and hash, not the filename alone.

## Timeline and evidence layers

```text
00-summary               operator notes, collection metadata, chronology
01-servicing-logs        CBS/DISM records for package resolution and source failures
02-windows-update-logs   ETL/Windows Update trace evidence
03-panther-setup-logs    Archived Nov 6 Setup rollback and migration evidence
04-package-evidence      source identity, listings, hashes, candidate package metadata
05-system-state          point-in-time local package/system state
06-event-logs            WU/restart/boot event exports
07-hashes                partial hash lists; compare against current tree cautiously
08-attribution           UUP/source identification notes
09-large-payload-references links/notes for payloads not fully duplicated into summary
10-16                    post-restart state, RestoreHealth branches, scans
WindowsUpdate            complete workbench payload/source tree; many repeated and nested artifacts
```

Use `evidence-ledger.md` for claim-level sourcing. Use `branch-map.md` for experiment outcomes. Use `nested-package-walkthrough.md` for the exact MSU > inner WIM > four MUM chain. These documents deliberately do not turn the entire payload tree into a flat set of files.

## Timestamp and coverage boundaries

- The seven EVTX files under `06-event-logs` have a collection/write time of Nov 19, 2026 around 06:14 local time. They predate the final Nov 20 Windows Update refresh; the Nov 20 Event 19/1074/boot evidence comes from later records outside this archive.
- `10-postrestart-verification` contains two Nov 19 DISM ScanHealth outputs at 12:27 and 12:29 stating “The component store is repairable,” plus SFC `/verifyonly` reporting no integrity violations. Later direct scans in the follow-up workbench named `.1746` payload errors; the clean DISM/SFC state was only recorded after the separate Nov 20 WU refresh.
- `03-panther-setup-logs` is temporally mixed. The large archived `NewOs/Panther/setupact.log` records the profile-suffix rollback on Nov 6, not the separate Nov 20 Settings Recovery rollback. The Nov 20 Setup result was captured from live `$WINDOWS.~BT` logs outside the H: archive.
## Inventory limitations and safe reuse

- Counts and sizes are a read-only snapshot as of 2026-11-24; file timestamps span 2016-07-19 to 2026-11-19 in the collected inventory. Files can be added after this snapshot.
- Extension totals are classification aids, not semantic truth; `.wim`, `.xml`, and `.log` may contain multiple unrelated roles.
- Do not assume files with equal names, lengths, or embedded versions are duplicates or interchangeable.
- `07-hashes/SHA256SUMS.tsv` has 1,215 rows using literal backtick-`t` separators (not actual tab bytes); its companion `.csv` has a header but data rows pack the fields into one quoted field. The original hash script used a single-quoted format string, explaining the literal separators. Manual field parsing found all 1,215 listed paths present with matching byte lengths and no repeated paths. This does not revalidate the stored SHA-256 values. The current 3,355-file snapshot contains 2,140 files outside those rows, so the manifest is partial relative to this snapshot.
- Original dossier stays unchanged. Do not deduplicate, rename, delete, or write temporary files inside it while documenting.
- For future snapshots, save a new dated inventory outside the evidence source and record the exact command/filter conditions.






