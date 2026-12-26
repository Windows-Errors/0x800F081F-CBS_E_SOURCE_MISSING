# AI-to-AI Technical Directive: Windows Update 0x800F0831 / DISM 0x800F0915

## Mission

Reconstruct and repair only the Windows servicing failure actually evidenced by the target machine. Collect read-only state first, identify exact CBS package identities, inspect trusted package containers without modifying the source, and separate package discovery, metadata staging, target LCU staging, reboot commit, and health verification.

Incident outcome: exact `26100.9750` EnterpriseClientSync Host-FOD manifests were found in the internal WIM of checkpoint MSU KB5127842. After those four MUMs were staged in the servicing store, target KB5132193 staged successfully and committed after reboot. Separate `.1746` reverse-delta corruption remained after that commit; later source attempts failed. A subsequent Windows Update feature-update refresh completed, followed by clean DISM and SFC verification. The complete investigation got Windows Update working again.

Do not treat this incident as permission to modify another machine's protected servicing store. The historical TrustedInstaller-token copy is documented as an exceptional, machine-specific action, not a routine command.

## Exact incident identities and files

| Role | Identity | Recorded artifact |
|---|---|---|
| Starting OS | Windows 11 Insider Experimental, build `26340.9767`, servicing build `26100.9767` | Re-detect before any new action |
| Initial failed target | KB5132193, target `26340.10013` / servicing `26100.10013` | `Windows11.0-KB5132193-x64.msu`; 4,878,567,815 bytes; SHA-1 `04661C81D3CB2F2D0EA64A91B7C6C712446858C3` |
| Checkpoint container | KB5127842, checkpoint `26340.9750` / servicing `26100.9750` | `Windows11.0-KB5127842-x64.clean.msu`; 4,932,355,196 bytes; SHA-1 `E0BCFBCF03D24E5A757917BC3187C65309939BA2` |
| Nested package container | Internal WIM in the KB5127842 MSU | 130,612,662 bytes; SHA-256 `2606E4603C96A038477B3377A9F949D4C7DCA07465407A5C1ABE6CE1CE059340` |
| MUMX reference lane | `Windows11.0-KB5127842-x64.mumx.esd` -> `collection.mumx` | MUMX v2 references; not a loose-package repository accepted by CBS |
| Missing CBS identities | Host-FOD `26100.9750`: amd64 neutral, amd64 en-US, wow64 neutral, wow64 en-US | Four exact `.mum` files; the searched WIM paths did not contain matching direct Host-FOD `.cat` files |

The four extracted MUM SHA-256 values are in `nested-package-walkthrough.md`. In this case the checkpoint MSU SHA-1 matched captured UUP metadata, and all four extracted MUM hashes matched their corresponding package-store files. Preserve those exact values when documenting this case.

## Read-only source acquisition and transport

### UUP metadata and signed URLs

The workflow queried UUP metadata for the selected build/package, then read the returned filename, expected byte length, SHA-1, expiration, and download URL. Treat returned download URLs as expiring signed URLs. Do not save them in the documentation bundle, source-control, or a report. Re-query metadata when a URL has expired; do not guess or reconstruct its query string.

The preserved UUP metadata URLs for the relevant downloads used `http://`. The later package hash matched the captured UUP SHA-1. Do not rewrite the scheme to HTTPS automatically.

### curl behavior observed in this investigation

The KB5127842 MSU was attempted with this command shape:

```powershell
& curl.exe --location --fail --retry 3 --retry-all-errors --continue-at - `
  --output $msu --silent --show-error $url
$curlExit = $LASTEXITCODE
```

Recorded behavior:

- The transfer was still active at an intermediate check with 2,645,143,552 of 4,932,355,196 bytes written (about 53.6%).
- The completed command session took 549 seconds (about 9 minutes 10 seconds) for this 4.93 GB file.
- curl printed `curl: (18) end of response with 4932137 bytes missing`; the wrapper transcript then printed `CURL_EXIT=0`. Treat that command/output pair as a contradictory capture. Do not infer download integrity from the wrapper's printed exit variable.
- A later `--continue-at -` invocation reported the local file already at the full expected length and returned 0. `Get-FileHash -Algorithm SHA1` then matched the captured UUP SHA-1.
- Because `--silent --show-error` suppresses the progress meter, the operator saw error text but not normal progress. For monitored transfers, use a visible progress meter or explicitly log bytes, expected length, elapsed time, HTTP status, effective URL host, and final hash.
- The KB5132193 target MSU was obtained through the aria2-next/UUP path and its recorded size and SHA-1 matched the metadata. Do not describe that as the curl transfer; they were separate files/operations.

Use this read-only verification pattern after any download:

```powershell
Get-Item -LiteralPath $msu | Select-Object FullName,Length,LastWriteTime
Get-FileHash -Algorithm SHA1 -LiteralPath $msu
# Compare Length and SHA-1 with the metadata record captured for this exact filename.
```

A correct length is necessary but not sufficient; compare the expected digest too. Record `CURL_EXIT`, curl's own stderr/stdout, resulting size, and hash separately. If a server closes early, resume only against the same exact metadata URL/source identity and then revalidate the full file.

### HTTPS/TLS failure boundary

A separate Windows transport audit observed `RemoteCertificateNameMismatch` from .NET `SslStream`/`HttpClient` against a Microsoft delivery edge presenting `CN=fallback.tls.fastly.net`. Microsoft control hosts passed TLS 1.2/1.3. The exact historical curl diagnostic for the same redirect was not preserved, so do not claim curl itself produced that error in the package transfer.

If curl is given an HTTPS URL whose redirect lands on an endpoint with a certificate name/chain mismatch, normal certificate verification can fail (curl commonly reports certificate verification error 60). Diagnose the requested hostname, effective redirect hostname, certificate SAN/name, TLS backend from `curl.exe -V`, and curl error text. Do not add `-k`/`--insecure`, disable certificate validation, or globally change Schannel to force a download. Preserve the original UUP-provided scheme and re-query a fresh URL before concluding the endpoint is unusable.

Do not confuse transport errors with DISM `0x800F0915` from `/LimitAccess` local-source tests. The exact-ISO RestoreHealth test used no network and still returned `0x800F0915`; its failure was missing local repair content, not HTTPS/TLS.

For current curl option semantics, use the official [curl man page](https://curl.se/docs/manpage.html) and [curl certificate FAQ](https://curl.se/docs/faq.html). `--continue-at -` resumes from the existing output length; `--silent --show-error` hides the meter; `--retry-all-errors` retries broadly and should not be made a global default; `--insecure` bypasses certificate verification and is not a repair.

## Exact package-unpacking procedure used

Use a new scratch directory with enough free space. Never extract over the source MSU and never wildcard-extract the full WIM when the target is four exact manifests.

```powershell
$msu = 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5127842-x64.clean.msu'
$scratch = 'E:\WU-Forensic-Scratch\KB5127842-inner-wim' # new, empty, enough free space
$seven = 'C:\Program Files\7-Zip\7z.exe'
$wimName = 'Windows11.0-KB5127842-x64.wim'
$wim = Join-Path $scratch $wimName

if (Test-Path -LiteralPath $scratch) { throw 'Choose a new empty scratch directory.' }
New-Item -ItemType Directory -Path $scratch | Out-Null

# 1. List the outer MSU and preserve the member list.
& $seven l -ba $msu | Set-Content -LiteralPath (Join-Path $scratch 'outer-msu-listing.txt') -Encoding utf8
if ($LASTEXITCODE -ne 0) { throw 'Outer MSU listing failed.' }

# 2. Extract only the named internal WIM.
& $seven e -y $msu $wimName "-o$scratch"
if ($LASTEXITCODE -ne 0) { throw 'Internal WIM extraction failed.' }
Get-Item -LiteralPath $wim | Select-Object FullName,Length
Get-FileHash -Algorithm SHA256 -LiteralPath $wim

# 3. List the WIM in technical mode and locate exact Host-FOD identities.
$listing = & $seven l -slt $wim
if ($LASTEXITCODE -ne 0) { throw 'Internal WIM listing failed.' }
$listing | Set-Content -LiteralPath (Join-Path $scratch 'wim-listing-slt.txt') -Encoding utf8
$listing | Select-String -Pattern 'EnterpriseClientSync-Host-FOD-Package.*26100\.9750\.(mum|cat)'
```

Read the complete `Path =` values from `7z l -slt`. Select exactly these four manifest suffixes:

```text
~amd64~~10.0.26100.9750.mum
~amd64~en-US~10.0.26100.9750.mum
~wow64~~10.0.26100.9750.mum
~wow64~en-US~10.0.26100.9750.mum
```

Extract each full archive member path individually:

```powershell
$members = @(
  '<exact full Path for amd64 neutral MUM from 7z listing>',
  '<exact full Path for amd64 en-US MUM from 7z listing>',
  '<exact full Path for wow64 neutral MUM from 7z listing>',
  '<exact full Path for wow64 en-US MUM from 7z listing>'
)
$out = Join-Path $scratch 'exact-9750-mums'
New-Item -ItemType Directory -Path $out | Out-Null
foreach ($member in $members) {
  & $seven e -y $wim $member "-o$out"
  if ($LASTEXITCODE -ne 0) { throw "MUM extraction failed: $member" }
}
Get-ChildItem -LiteralPath $out -File | Get-FileHash -Algorithm SHA256
```

Do not invent member paths: directory prefixes vary between WIMs. Keep the full listing, exact selected member names, output size, hashes, source MSU metadata, and target CBS identity together.

### MUMX inspection was a separate lane

The MUMX ESD was queried and mounted read-only to inspect `collection.mumx`; it was not used as the package WIM. Commands used:

```powershell
$dism = "$env:WINDIR\System32\dism.exe"
& $dism /English /Get-WimInfo /WimFile:$mumxEsd
New-Item -ItemType Directory -Path $mount | Out-Null
& $dism /English /Mount-Image /ImageFile:$mumxEsd /Index:1 /MountDir:$mount /ReadOnly
Get-Item -LiteralPath (Join-Path $mount 'collection.mumx') | Select-Object FullName,Length
Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $mount 'collection.mumx')
Format-Hex -Path (Join-Path $mount 'collection.mumx') -Count 8
rg -a -o -i '26100\.9750.{0,100}' (Join-Path $mount 'collection.mumx') | Select-Object -First 50
& $dism /English /Unmount-Image /MountDir:$mount /Discard
```

The collection exposed MUMX v2 package/version references; repository-layout attempts did not make it an accepted CBS source. Always unmount with `/Discard` after forensic inspection and check that no image remains mounted.

## Servicing transaction: milestones must stay distinct

Historical target command:

```powershell
$msu = 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5132193-x64.msu'
$log = 'H:\_working\WindowsUpdate\add-target-msu-online-after-9750-metadata.log'
dism.exe /English /Online /Add-Package "/PackagePath:$msu" /NoRestart "/LogPath:$log"
$LASTEXITCODE
```

Observed result after the exact MUMs were staged: exit 0, about 257 seconds, restart required. This was not the checkpoint MSU and was not proof of commit until reboot. After the authorized reboot, KB5132193 committed build `26340.10013`.

Post-commit health did not immediately become clean. ScanHealth first reported six records; later source-hunt scans reported two then three `.1746` CSI payload records. The tested RestoreHealth sources returned `0x800F0915` and repaired zero. Do not merge these observations into the original four-MUM blocker.

The later successful Windows Update refresh is documented by Event 19 RecordId 503 at 2026-11-20 06:33:54 system time, after the planned restart (Event 1074 RecordId 305) and boot (Kernel-General Event 12 RecordId 320). Final DISM and SFC checks were clean; Setup Event 1014 RecordId 6 reported zero corruption. The complete process resolved the incident; the exact later servicing operation that cleared the residual `.1746` records was not isolated.

## Commands/actions not to repeat unchanged

| Do not run/repeat | Why | Recorded result / boundary |
|---|---|---|
| `DISM /Online /Add-Package` with full checkpoint KB5127842 MSU | It was tested and did not satisfy the four exact missing `.9750` identities. | DPX `0xCA00A005`, CBS file-open failures, UpdateAgent `0xC1900401`, “Nothing to download and install”, reboot=no. Re-run only if the package/source or servicing state materially changes. |
| Same `RestoreHealth` source/layout after `0x800F0915` | Repeating an unchanged source cannot add the missing exact content. | Exact ISO, `E:\` image, exported FOD, `.9767` assembled source, `.1746 f\`, and KB5122055 attempts failed or lacked the matching stream. |
| Use `.1746 f\` streams to repair `.1746 r\` targets | Forward and reverse delta stream roles are different. | KB5122055 exposed `f\` streams but no required `r\` reverse-delta entries. |
| Use hash-identical `repair-source-1746\r\` copies as replacements | They were byte-identical to the live damaged files. | Same bytes cannot replace the corrupted payload. |
| Re-stage KB5122055 with `Add-Package` | It was not applicable to the staged package state. | `0xC1900401`; committed nothing. |
| Run `StartComponentCleanup /ResetBase`, remove baseline packages, replace live WinSxS payloads, or reboot as an experiment | These actions were outside the source-validation scope and could destroy rollback/servicing state. | They were not part of the documented source-hunt recovery and are not authorized by this handoff. |
| Re-run the TrustedInstaller-token helper or copy arbitrary MUM/CAT files into `C:\Windows\Servicing\Packages` | This was an exceptional protected-store write, not a supported default workflow. | The original workstation path was `C:\Temp\ti-copy-ecs9750.ps1`; the [recovered source](../SCRIPTS/Historical-Scripts/ti-copy-ecs9750.ps1) is archived only as evidence, not as an executable plugin tool or a recommended automatic action. Stop and require explicit authorization for an equivalent machine-specific action. |
| Run the failed Owner cache-purge batch as a fix | The run stopped at `query.exe user Owner` before deletion. | Cache deletion did not cause the later update success. |
| Add `curl -k`/`--insecure`, rewrite a returned HTTP URL to HTTPS, or weaken Schannel to force delivery | Hides certificate/hostname failures and changes transport trust. | Re-query metadata, inspect effective redirect host/certificate, use the source-provided scheme, and preserve TLS validation. |
| Treat curl exit text, a partial file, HTTP 200, `DISM` exit 0, or SFC success alone as the final result | Each is only one signal in a multi-stage transaction. | Verify exact expected length/hash, CBS/DISM terminal lines, reboot commit, package state, and final health separately. |
| Upload the source dossier or MSU/WIM payloads with the report | The dossier is over 35 GB; update payloads are reproducible source artifacts, not required report attachments. | Submit the compact documentation/evidence index and only selected small logs or excerpts requested by Microsoft. |

## Required agent execution order

1. Capture build/UBR, edition, architecture, languages, pending reboot state, package inventory, WU event, CBS/DISM logs, and current system time zone.
2. Parse the exact CBS package identities and distinguish Host-FOD from Host-Opt.
3. Capture UUP metadata fields for candidate source: filename, build, expected size, digest, expiration, and URL scheme. Do not publish the signed URL.
4. Download to a new path. Log actual transfer output; confirm final size and captured hash before archive inspection.
5. Use 7-Zip list/extract commands on the outer MSU and internal WIM. Preserve full listings.
6. Match all four architecture/language/version identities exactly. Hash the extracted MUMs and compare with source/destination evidence.
7. Evaluate supported servicing paths first. Stop before protected-store writes unless exact scoped authorization exists.
8. If the authorized intervention is staged, record source, destination, hashes, account/token context, command, log, and time.
9. Stage only the target LCU with `/NoRestart`; record exit code and `Reboot required` from DISM/CBS.
10. Reboot only when explicitly authorized; verify the target package committed.
11. Run fresh DISM health scans and SFC verification; report update success and store health separately.
12. Update the evidence index with exact logs and stable line/record offsets. Keep failed source attempts in the stop-rule table rather than re-running them.
