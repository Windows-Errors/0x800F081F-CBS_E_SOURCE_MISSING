$ErrorActionPreference='Stop'
$out='H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19\09-large-payload-references\payload-reference-sha256.csv'
$paths=@(
 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5127842-x64.clean.msu',
 'H:\_working\WindowsUpdate\UUP-26340.10013-EnterpriseClientSync\Windows11.0-KB5132193-x64.msu',
 'H:\_working\WindowsUpdate\UUP-26340.9750-EnterpriseClientSync\msu-wim-inspect\Windows11.0-KB5127842-x64.wim'
)
$rows=foreach($p in $paths){$i=Get-Item -LiteralPath $p; $h=Get-FileHash -LiteralPath $p -Algorithm SHA256; [pscustomobject]@{SourcePath=$p;SizeBytes=$i.Length;SHA256=$h.Hash;SHA1=(Get-FileHash -LiteralPath $p -Algorithm SHA1).Hash}}
$rows | Export-Csv -LiteralPath $out -NoTypeInformation -Encoding utf8
