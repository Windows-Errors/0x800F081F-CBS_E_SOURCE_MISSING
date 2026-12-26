# Modernized from the recovered build-specific monitor; no fixed target or workstation path.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$LogPath,
    [ValidateRange(1,3600)][int]$IntervalSeconds = 15,
    [ValidateRange(1,100000)][int]$MaxSamples = 120,
    [string]$TargetVersion
)
$ErrorActionPreference = 'Stop'
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($LogPath)
# Create only the requested log file, never overwrite an existing log or create parent directories.
$stream = [IO.File]::Open($destination, [IO.FileMode]::CreateNew)
$stream.Dispose()
function Write-MonitorLog {
    param([string]$Message)
    Add-Content -LiteralPath $destination -Encoding utf8 -Value ("{0}`t{1}" -f (Get-Date -Format o),$Message)
}
function Get-TrackedFile {
    param([string]$Path)
    $item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    if (-not $item) { return 'missing or inaccessible' }
    "size=$($item.Length);lastWrite=$($item.LastWriteTime.ToString('o'))"
}
$reporting = Join-Path $env:SystemRoot 'SoftwareDistribution/ReportingEvents.log'
$panther = Join-Path ($env:SystemDrive + '\') '$WINDOWS.~BT/Sources/Panther'
$last = ''; $lastReport = ''; $lastHeartbeat = Get-Date
Write-MonitorLog "MONITOR_START interval=$IntervalSeconds;maxSamples=$MaxSamples;target=$TargetVersion"
try {
    for ($i = 0; $i -lt $MaxSamples; $i++) {
        $cv = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $tail = (Get-Content -LiteralPath $reporting -Tail 6 -ErrorAction SilentlyContinue) -join ' || '
        $snapshot = [ordered]@{
            build = "$($cv.CurrentBuild).$($cv.UBR)"
            services = @(Get-Service -Name wuauserv,bits,cryptsvc,TrustedInstaller -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name)=$($_.Status)" })
            processes = @(Get-Process -Name SetupHost,WindowsUpdateBox,MoUsoCoreWorker,TiWorker,TrustedInstaller,UsoClient -ErrorAction SilentlyContinue | ForEach-Object { "$($_.ProcessName):$($_.Id)" })
            cbs = Get-TrackedFile (Join-Path $env:SystemRoot 'Logs/CBS/CBS.log')
            setupact = Get-TrackedFile (Join-Path $panther 'setupact.log')
            setuperr = Get-TrackedFile (Join-Path $panther 'setuperr.log')
            reporting = Get-TrackedFile $reporting
            rebootPendingXml = Test-Path -LiteralPath (Join-Path $env:SystemRoot 'WinSxS/pending.xml')
            cbsRebootPending = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
            sessionManagerRename = [bool](Get-ItemPropertyValue -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue)
        }
        $fingerprint = $snapshot | ConvertTo-Json -Compress
        if ($tail -ne $lastReport) {
            $match = if ($TargetVersion) { $tail -match [regex]::Escape($TargetVersion) } else { 'not requested' }
            Write-MonitorLog "REPORTING_TAIL_CHANGED targetMatch=$match $tail"
            $lastReport = $tail
        }
        if ($fingerprint -ne $last -or ((Get-Date) - $lastHeartbeat).TotalSeconds -ge 60) {
            Write-MonitorLog "SNAPSHOT $fingerprint"
            $last = $fingerprint
            $lastHeartbeat = Get-Date
        }
        if ($i + 1 -lt $MaxSamples) { Start-Sleep -Seconds $IntervalSeconds }
    }
} finally {
    Write-MonitorLog 'MONITOR_STOP'
}
