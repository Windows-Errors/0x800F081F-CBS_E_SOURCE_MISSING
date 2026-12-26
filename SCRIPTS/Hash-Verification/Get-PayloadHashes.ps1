# Modernized from hash-payload-references.ps1. No fixed source build or drive.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$SourcePath,
    [Parameter(Mandatory)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
$out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
$rows = foreach ($p in $SourcePath) {
    $item = Get-Item -LiteralPath $p
    if ($item.PSIsContainer) { throw "Expected a file: $p" }
    if ($item.FullName -eq $out) { throw 'Output cannot be a source file.' }
    [pscustomobject]@{
        SourcePath = $item.FullName
        SizeBytes = $item.Length
        SHA256 = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
        SHA1 = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA1).Hash
    }
}
$rows | Export-Csv -LiteralPath $out -NoTypeInformation -Encoding utf8 -NoClobber
