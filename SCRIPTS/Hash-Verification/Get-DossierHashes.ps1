# Modernized from hash-feedback-dossier.ps1. Writes real tab-separated fields.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$EvidenceRoot,
    [Parameter(Mandatory)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
$root = Get-Item -LiteralPath $EvidenceRoot
if (-not $root.PSIsContainer) { throw 'EvidenceRoot must be a directory.' }
$prefix = $root.FullName.TrimEnd([char[]]@('\','/')) + [IO.Path]::DirectorySeparatorChar
$out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
if (Test-Path -LiteralPath $out) { throw "Refusing to overwrite $out" }
$files = @(Get-ChildItem -LiteralPath $root.FullName -Recurse -File -Force |
    Where-Object {
        $relative = $_.FullName.Substring($prefix.Length)
        $_.FullName -ne $out -and $relative -notmatch '(?i)(^|[\\/])\.git([\\/]|$)'
    } | Sort-Object FullName)
if (-not $files.Count) { throw 'No files found to hash.' }
$rows = foreach ($file in $files) {
    [pscustomobject]@{
        SHA256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
        SizeBytes = $file.Length
        RelativePath = $file.FullName.Substring($prefix.Length)
    }
}
# Export-Csv with a real tab delimiter quotes fields correctly, including paths with spaces.
$rows | Export-Csv -LiteralPath $out -Delimiter "`t" -NoTypeInformation -Encoding utf8 -NoClobber
Write-Output "Hashed $($rows.Count) files. Verify hydrated LFS content separately if applicable."
