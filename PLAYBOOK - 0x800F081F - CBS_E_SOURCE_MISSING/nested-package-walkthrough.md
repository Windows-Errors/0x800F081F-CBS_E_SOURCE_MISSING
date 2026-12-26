# Nested MSU > WIM > package metadata walkthrough

## Purpose and limits

This is the transcript-backed reconstruction of one successful source-discovery path. It explains how four package metadata files from the recorded checkpoint source were located and verified. It is **not** a general instruction to copy files into the component store. For another machine, first establish that the requested package identities, architecture, language, build, source provenance, and servicing state match. Prefer Microsoft-supported servicing commands and a valid Features on Demand source repository.

The incident's unusually privileged TrustedInstaller-token copy mechanism is described only to explain the historical chain. Do not run it as a default workflow. A safe general-purpose plugin should diagnose and produce an approved plan; direct Servicing\Packages writes require a separate, explicit operator decision and an incident-specific rollback plan.

## Container and version map

```text
UUP metadata locator: build 26340.9750 / amd64 / KB5127842
  `-- Windows11.0-KB5127842-x64.clean.msu
       |    size 4,932,355,196 bytes
       |    SHA-1 E0BCFBCF03D24E5A757917BC3187C65309939BA2
       |-- Windows11.0-KB5127842-x64.mumx.esd
       |    SHA-256 A8872F03449769F4E682C2468FFBA35D2B76FBF68835EF300CE59D95DD26D77A
       |    `-- collection.mumx: MUMX v2, 137,309,195 bytes
       |         SHA-256 5D54C98F08B33EDD6ACE21B46B57B51F9D61146E97DE292B4C9B5F26BBC6809E
       |         134 raw 26100.9750 references; 2 EnterpriseClientSync; 17 WorkFolders
       |-- PSF and servicing-stack members
       `-- Windows11.0-KB5127842-x64.wim
            size 130,612,662 bytes
            SHA-256 2606E4603C96A038477B3377A9F949D4C7DCA07465407A5C1ABE6CE1CE059340
            `-- image content
                 |-- direct Host-FOD metadata: 4 required 26100.9750 MUMs
                 |   architecture x language = amd64/wow64 x neutral/en-US
                 |   no matching direct FOD CAT found in the searched WIM paths
                 `-- Host-Opt metadata: signed .9750 MUM/CAT also found
                     (separate test classified package as superseded)

Separate target update:
  `-- Windows11.0-KB5132193-x64.msu
       |    size 4,878,567,815 bytes; SHA-1 04661C81D3CB2F2D0EA64A91B7C6C712446858C3
       |-- embedded MUMX references 26100.9750, 26100.9767, 26100.10013,
       |   EnterpriseClientSync, and WorkFolders
       `-- target OS/LCU action -> 26340.10013 / 26100.10013 after reboot
```

KB5127842 is the 26340.9750 checkpoint source container; it is not the target LCU applied in the successful retry. The target LCU is KB5132193. The outer checkpoint MSU happened to be stored under a workbench directory named for target 26340.10013, which can mislead readers: the UUP record identifies the checkpoint as 26340.9750. The MUMX ESD and internal WIM are two separate nested lanes. The `collection.mumx` is MUMX v2 and records version/package references; the WIM exposes package files. Extracting MUMs did not install the FOD payload or apply the LCU.


## Earlier full checkpoint application attempt

Before the useful inner-WIM discovery, the verified `KB5127842` full checkpoint MSU was submitted to online DISM with `/Online /Add-Package /NoRestart`. The archived log `01-servicing-logs/workbench-logs/KB5127842-online-20261119-1244.log` records a DPX range-read error `0xCA00A005` (line 59); at lines 2506-2520 CBS still failed opening the same four direct Host-FOD `.9750` identities; at lines 5066-5096 UpdateAgent reported `0xC1900401`; DISM then said `Nothing to download and install` and `Reboot required=no` at lines 5123-5127. Therefore this attempt did not establish that KB5127842 repaired or installed the required packages. It preceded the read-only nested-WIM discovery described below. Do not read the final “Declaring success” string in isolation from CBS and UpdateAgent errors.

## MUMX metadata lane inspection

The `.mumx.esd` was handled as a separate image/container from the internal package WIM. DISM `/Get-WimInfo` identified its image; it was mounted read-only, and the mounted image exposed `collection.mumx`. The collection began with the MUMX v2 header, was byte-hashed, and was searched as raw binary for version/package references. It had useful inventory/reference strings but did not expose the four direct package manifests as loose files or become an accepted CBS source when tried in repository layouts. Do not confuse this `collection.mumx` reference collection with the WIM that contained the four extractable MUM files.

Observed command pattern for read-only inspection. Supply the actual extracted member path and a new, empty scratch mount directory:

```powershell
$msuDir = 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync'
$mumxEsd = Join-Path $msuDir 'inner\Windows11.0-KB5127842-x64.mumx.esd'
$mount = Join-Path $msuDir 'mumx-inspect-mount'
$dism = "$env:WINDIR\System32\dism.exe"

& $dism /English /Get-WimInfo /WimFile:$mumxEsd
New-Item -ItemType Directory -Path $mount -Force | Out-Null
& $dism /English /Mount-Image /ImageFile:$mumxEsd /Index:1 /MountDir:$mount /ReadOnly
Get-Item -LiteralPath (Join-Path $mount 'collection.mumx') | Select-Object FullName,Length
Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $mount 'collection.mumx')
Format-Hex -Path (Join-Path $mount 'collection.mumx') -Count 8
rg -a -o -i '26100\.9750.{0,100}' (Join-Path $mount 'collection.mumx') | Select-Object -First 50
& $dism /English /Unmount-Image /MountDir:$mount /Discard
```
The historical transcript separately mounted `collection.mumx` with DISM for format probing; that did not turn it into a servicing source. Mounts were explicitly discarded and the final mounted-image query was empty. Because MUMX internals are not a stable public authoring contract, use these commands only for forensic inspection, not to build or modify a new MUMX container.
The local checkpoint MSU is preserved in the dossier at `WindowsUpdate/UUP-26340.10013-EnterpriseClientSync/Windows11.0-KB5127842-x64.clean.msu`. Its current SHA-1 was recalculated and matches the SHA-1 in the UUP metadata captured in `00-summary/active-session-note.md`. The API JSON has no SHA-256 and zero size values for its downloadable file entries; keep the local hash and source record together. The embedded WIM and MUMX ESD hashes appear in `07-hashes/SHA256SUMS.csv`; the outer MSU itself is not in that SHA256 manifest.

The target KB5132193 MUMX was also inspected; its references show that `.9750` and `.9767` material is nested alongside `.10013` target content. This is why a checkpoint/container version can be older than the final LCU version without making the two MSUs interchangeable.
## What CBS asked for

The initial CBS missing-manifest records named four direct Host-FOD package identities at version `26100.9750`:

| Architecture | Language | Package role | Expected artifact |
|---|---|---|---|
| amd64 | neutral | base language-neutral Host FOD | `.mum` |
| amd64 | en-US | English language satellite | `.mum` |
| wow64 | neutral | 32-bit-on-64-bit language-neutral Host FOD | `.mum` |
| wow64 | en-US | English 32-bit satellite | `.mum` |

The container search found those four MUM files, but no corresponding direct FOD CAT files at those exact paths. Separately, DISM logs also contain a Host-Opt `.9750` package-key/local-source-not-found message. That is not one of the four Host-FOD missing-manifest identities in the CBS corruption records; keep the two observations distinct and do not claim that the four Host-FOD MUMs also resolve Host-Opt. This absence matters: do not imply the WIM supplied a complete independently installable package or a matching catalog when it did not. The candidate MUM SHA-256 values were compared against the corresponding live package-store files; each comparison was equal. This disproved the earlier hypothesis that the candidates were synthesized or altered.

## Source investigation that informed the route

- The normal LOF CAB repository exposed base FOD package content at `.1`/`.6`, but CBS required direct `.9750` metadata identities. The UUP/Dump metadata maps KB5127842 to 26340.9750, while the target KB5132193 MUMX references `.9750`, `.9767`, and `.10013`; the checkpoint version is therefore a nested prerequisite/context version rather than the final target version.
- The exported FOD repository and Add-Capability route did not make the direct requested metadata appear during the initial failure.
- Microsoft documents that FOD satellite packages use a correctly structured source repository and are generally added as capabilities, not by copying arbitrary CABs into the repository. A compliant repository is still not proof that it contains the exact identity/version currently missing from CBS.
- The combined checkpoint MSU offered a second container to inspect. Its SHA-1 matched the captured UUP metadata, and its internal WIM contained the exact requested metadata identity even though standalone CABs did not. Before the WIM route was found, the target KB5132193 MSU had failed while still staging its SSU; its LCU had not installed.

The failed Add-Capability result is incident-specific: it does not establish that Add-Capability is generally wrong, nor that a repository can be judged invalid solely by this case.

## Read-only discovery and extraction commands

The commands below reproduce the non-system-mutating archive-inspection portion. `7z` means the installed 7-Zip command-line executable. Use a separate scratch directory with enough free disk space. Do not extract on top of the source MSU, do not overwrite the source, and retain the input path and hash/provenance.

```powershell
$msu = 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5127842-x64.clean.msu'
$scratch = 'E:\WU-Forensic-Scratch\KB5127842-inner-wim' # new, empty path on a volume with enough free space
$wim = Join-Path $scratch 'Windows11.0-KB5127842-x64.wim'
$seven = 'C:\Program Files\7-Zip\7z.exe'
if (Test-Path -LiteralPath $scratch) { throw 'Choose a new scratch path; do not overwrite prior evidence.' }
New-Item -ItemType Directory -Path $scratch | Out-Null

# Record outer MSU members before extraction.
$outerListing = Join-Path $scratch 'outer-msu-listing.txt'
& $seven l -ba $msu | Set-Content -LiteralPath $outerListing -Encoding utf8
if ($LASTEXITCODE -ne 0) { throw '7-Zip outer listing failed.' }

# Extract only the named internal WIM to the new scratch directory.
& $seven e -y $msu 'Windows11.0-KB5127842-x64.wim' "-o$scratch"
if ($LASTEXITCODE -ne 0) { throw 'Internal WIM extraction failed.' }
Get-Item -LiteralPath $wim | Select-Object FullName,Length
Get-FileHash -Algorithm SHA256 -LiteralPath $wim

# Inspect WIM members in technical listing format, then filter exact package identities.
$listing = & $seven l -slt $wim
if ($LASTEXITCODE -ne 0) { throw '7-Zip WIM listing failed.' }
$listing | Set-Content -LiteralPath (Join-Path $scratch 'wim-listing-slt.txt') -Encoding utf8
$listing | Select-String -Pattern 'EnterpriseClientSync-Host-FOD-Package.*26100\.9750\.(mum|cat)'
```

Evidence from the preserved session records an extracted WIM size of 130,612,662 bytes. Recheck that value when reproducing; it is a fingerprint for this source instance, not a universal expected size.

To extract only a specific, fully enumerated member, use its exact archive member name/path from `7z l -slt` output. The transcript used individual `7z e -y $w $n "-o$out"` calls for each named MUM. For a new examination, take each full member path from the archive listing and match the four CBS identities exactly:

| Member identity suffix | Meaning |
|---|---|
| `~amd64~~10.0.26100.9750.mum` | amd64, neutral |
| `~amd64~en-US~10.0.26100.9750.mum` | amd64, en-US |
| `~wow64~~10.0.26100.9750.mum` | wow64, neutral |
| `~wow64~en-US~10.0.26100.9750.mum` | wow64, en-US |

```powershell
$seven = 'C:\Program Files\7-Zip\7z.exe'
$out = 'E:\WU-Forensic-Scratch\exact-9750-mums' # use a new, empty scratch location
New-Item -ItemType Directory -Path $out -Force | Out-Null
$listing = & $seven l -slt $wim
$listing | Select-String -Pattern '^Path = .*EnterpriseClientSync-Host-FOD-Package.*26100\.9750\.(mum|cat)$'

# Copy the exact full Path values shown above into this array; keep all four identities distinct.
$members = @(
  '<exact archive Path for amd64 neutral MUM>',
  '<exact archive Path for amd64 en-US MUM>',
  '<exact archive Path for wow64 neutral MUM>',
  '<exact archive Path for wow64 en-US MUM>'
)
foreach ($member in $members) {
  & $seven e -y $wim $member "-o$out"
  if ($LASTEXITCODE -ne 0) { throw "7-Zip extraction failed for $member with $LASTEXITCODE" }
}
Get-ChildItem -LiteralPath $out -File | Get-FileHash -Algorithm SHA256
```

The placeholders are deliberate: archive member directories vary between source containers. Never guess an internal path from a package filename. Do not wildcard-extract the whole WIM when four exact members are the evidence target. Retain the listing output, exact member path, extraction command, output file size, and hash.

## Hash evidence from this case

| Package identity | SHA-256 |
|---|---|
| amd64 neutral `.9750` MUM | `9A02BF9200EC498017964F0485C2D71D7CF7C3B46A4DB7D4F1C8B40205AA930F` |
| amd64 en-US `.9750` MUM | `B66FB30A619DE0E3DED6BD5F6C46EF2032B851D6462E2A58A6A221F0EEB7F5F` |
| wow64 neutral `.9750` MUM | `79611F7FE9211A91D5E0838C3097DC77D6C2115B3234F6CCCD62B3196BC3D6F3` |
| wow64 en-US `.9750` MUM | `64ED937BACBCA6AF1E7F86A615BE483EED9B2976BFF672AC1835D2582B35FEDB` |

The recorded SHA-256 values are the four extracted MUM fingerprints from this case. Their source chain is clear: the checkpoint MSU SHA-1 matched captured UUP metadata, and each extracted MUM SHA-256 matched its corresponding package-store copy byte-for-byte. This is how the exact CBS-requested manifests were identified and staged. For another incident, repeat the identity and hash checks against that machine's source and package state.

## Why not simply use the FOD CABs?

A CAB, MUM, CAT, MUMX, WIM, ESD, MSU, PSF, and CIX refer to different package/container/metadata roles. Similar names or build values are not interchangeable. This case's standalone FOD CAB repository exposed `.1`/`.6` package variants; CBS requested four direct `.9750` MUM identities. The correct next move was to search another exact, trusted source container for the identities CBS named, not to rename a CAB or fabricate a MUM.

The WIM search found direct MUMs but not direct corresponding CATs. That is a significant caveat. The observed operation was metadata staging to unblock CBS resolution so the target LCU could stage; it was not a supported FOD capability installation using these four files.

## Historical staging and target retry: two distinct operations

### A. Staging the four MUMs

Elevated administrator copy and PsExec SYSTEM copy attempts failed with Access Denied. The historical successful operation used a temporary C# `CreateProcessAsUser` helper to duplicate a live TrustedInstaller process token and invoke Robocopy. Afterward, source/destination hashes were equal. The [recovered original helper](../SCRIPTS/Historical-Scripts/ti-copy-ecs9750.ps1) is preserved for provenance only; its [result file](../SCRIPTS/Historical-Results/ti-copy-result.txt) records a process-information exception and does not independently establish copy success. The hash comparisons remain the separate evidence.

This was a highly privileged, narrow workaround applied to this machine's servicing store. It bypassed the normal account's access boundary. It is not a general-purpose recipe, should not be packaged as an automatically runnable helper, and must not be attempted on another machine from this document. A reusable agent should stop here and present: exact identity evidence, provenance/hash evidence, the absence of matching CAT members, the supported options already considered, required backup/rollback, and a request for explicit authorization or Microsoft support escalation.

### B. Staging the target LCU

After metadata staging, the transcript-backed target command was:

```powershell
$msu = 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5132193-x64.msu'
$log = 'H:\_working\WindowsUpdate\add-target-msu-online-after-9750-metadata.log'
dism.exe /English /Online /Add-Package "/PackagePath:$msu" /NoRestart "/LogPath:$log"
$LASTEXITCODE
```

Observed: DISM exit code 0, approximately 257 seconds, restart required. `/NoRestart` suppressed an immediate restart. This was the turning point for the original `0x800F0831` failure: once the exact manifests CBS had requested were in place, the target KB5132193 package staged successfully. The reboot then committed build `26340.10013`. The logs show the before-and-after transition directly. Package staging, reboot commit, and the later component-store health recovery remain separate milestones.

## Interpretation sequence

```text
CBS names exact missing identities
  -> inspect trusted candidate containers without modifying Windows
  -> find exact identities and architecture/language variants
  -> hash and compare; record absent catalog members
  -> prefer supported servicing path; stop if identity/source does not match
  -> if separately authorized exceptional staging occurs, verify destination bytes
  -> stage target LCU (separate package, separate log)
  -> hold reboot until user/maintenance gate
  -> reboot, then verify commit and health
```

## Reproduction evidence to capture

For every new case, preserve:

1. OS edition, display/build/UBR, underlying servicing version, architecture, install languages, boot/pending state.
2. Original CBS package identity and error lines with log timestamp.
3. Source publisher, download location, file hash, file size, and source collection metadata.
4. Outer MSU member listing and exact extracted WIM path, size, hash.
5. WIM member listing with exact full MUM names, architecture, language, version, and catalog presence/absence.
6. Extracted MUM hashes, provenance, and whether exact target package identity matches the CBS request.
7. Exact operation, account/token context, logs, exit status, reboot-required status, and whether a reboot actually happened.
8. Post-reboot build, package state, pending actions, DISM health and SFC results.

Do not publish private user SID/profile paths from the original archive. Replace them in examples and keep the original evidence private.












