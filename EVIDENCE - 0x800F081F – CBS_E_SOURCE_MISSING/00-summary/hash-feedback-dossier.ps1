$ErrorActionPreference = 'Stop'
$root = 'H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19'
$hashDir = Join-Path $root '07-hashes'
$manifest = Join-Path $hashDir 'SHA256SUMS.tsv'
$log = Join-Path $hashDir 'hash-run.log'
try {
  "Started $(Get-Date -Format o)" | Set-Content -LiteralPath $log -Encoding utf8
  $rows = foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.FullName -notlike ($hashDir + '\SHA256SUMS.tsv') -and $_.FullName -notlike ($hashDir + '\SHA256SUMS.csv') -and $_.FullName -notlike ($hashDir + '\hash-run.log') }) {
    $h = Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256
    [pscustomobject]@{ SHA256 = $h.Hash; SizeBytes = $file.Length; RelativePath = $file.FullName.Substring($root.Length + 1) }
  }
  $rows | Sort-Object RelativePath | ForEach-Object { '{0}`t{1}`t{2}' -f $_.SHA256,$_.SizeBytes,$_.RelativePath } | Set-Content -LiteralPath $manifest -Encoding utf8
  "Completed $(Get-Date -Format o); files=$($rows.Count)" | Add-Content -LiteralPath $log -Encoding utf8
} catch {
  "FAILED $(Get-Date -Format o): $($_.Exception.Message)" | Add-Content -LiteralPath $log -Encoding utf8
  exit 1
}
