[CmdletBinding()]
param(
    [string]$LogPath = "C:\Users\Owner\Documents\Codex\WindowsUpdateMonitor\windows-update-monitor.log",
    [int]$IntervalSeconds = 15,
    [string]$TargetVersion = "26340.9767"
)

$ErrorActionPreference = 'SilentlyContinue'
$logDirectory = Split-Path -Parent $LogPath
if ($logDirectory) {
    New-Item -ItemType Directory -Force -Path $logDirectory | Out-Null
}

function Write-MonitorLog {
    param([string]$Message)
    $stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff zzz'
    Add-Content -LiteralPath $LogPath -Value ("{0}`t{1}" -f $stamp, $Message) -Encoding UTF8
}

function Get-FileState {
    param([string]$Path)
    $item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    if (-not $item) { return 'missing' }
    return ("size={0};lastWrite={1}" -f $item.Length, ($item.LastWriteTime.ToString('o')))
}

function Get-ProcessState {
    $names = @('SetupHost', 'WindowsUpdateBox', 'MoUsoCoreWorker', 'TiWorker', 'TrustedInstaller', 'UsoClient')
    $found = foreach ($name in $names) {
        Get-Process -Name $name -ErrorAction SilentlyContinue | ForEach-Object {
            "{0}[pid={1};start={2}]" -f $_.ProcessName, $_.Id, $_.StartTime.ToString('o')
        }
    }
    if (-not $found) { return 'none' }
    return ($found -join ',')
}

function Get-ServiceState {
    $names = @('wuauserv', 'bits', 'cryptsvc', 'TrustedInstaller')
    $found = foreach ($name in $names) {
        $service = Get-Service -Name $name -ErrorAction SilentlyContinue
        if ($service) { "{0}={1}" -f $service.Name, $service.Status }
    }
    if (-not $found) { return 'unavailable' }
    return ($found -join ',')
}

function Get-ReportingTail {
    $path = 'C:\Windows\SoftwareDistribution\ReportingEvents.log'
    if (-not (Test-Path -LiteralPath $path)) { return 'missing' }
    $lines = Get-Content -LiteralPath $path -Tail 6 -ErrorAction SilentlyContinue
    if (-not $lines) { return 'empty' }
    return (($lines -join ' || ') -replace '[\r\n\t]+', ' ')
}

function Get-Snapshot {
    $currentVersion = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $build = "{0}.{1}" -f $currentVersion.CurrentBuild, $currentVersion.UBR
    [ordered]@{
        build = $build
        processes = Get-ProcessState
        services = Get-ServiceState
        setupact = Get-FileState 'C:\$WINDOWS.~BT\Sources\Panther\setupact.log'
        setuperr = Get-FileState 'C:\$WINDOWS.~BT\Sources\Panther\setuperr.log'
        cbs = Get-FileState 'C:\Windows\Logs\CBS\CBS.log'
        reporting = Get-FileState 'C:\Windows\SoftwareDistribution\ReportingEvents.log'
        reportingTail = Get-ReportingTail
        rebootPending = [bool](Test-Path -LiteralPath 'C:\Windows\WinSxS\pending.xml')
        sessionManagerRename = [bool]((Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue).PendingFileRenameOperations)
    }
}

$hostName = $env:COMPUTERNAME
Write-MonitorLog ("MONITOR_START pid={0};target={1};intervalSeconds={2};host={3}" -f $PID, $TargetVersion, $IntervalSeconds, $hostName)
$baseline = Get-Snapshot
Write-MonitorLog ("BASELINE " + (($baseline | ConvertTo-Json -Compress) -replace '[\r\n]+', ' '))

$lastFingerprint = ''
$lastHeartbeat = Get-Date
$lastReportingTail = $baseline.reportingTail

try {
    while ($true) {
        $snapshot = Get-Snapshot
        $fingerprint = (($snapshot | ConvertTo-Json -Compress) -replace '[\r\n]+', ' ')
        $now = Get-Date

        if ($snapshot.reportingTail -ne $lastReportingTail) {
            Write-MonitorLog ("REPORTING_TAIL_CHANGED targetMatch={0} {1}" -f ($snapshot.reportingTail -match [regex]::Escape($TargetVersion)), $snapshot.reportingTail)
            $lastReportingTail = $snapshot.reportingTail
        }

        if (($fingerprint -ne $lastFingerprint) -or (($now - $lastHeartbeat).TotalSeconds -ge 60)) {
            Write-MonitorLog ("SNAPSHOT " + $fingerprint)
            $lastFingerprint = $fingerprint
            $lastHeartbeat = $now
        }

        Start-Sleep -Seconds $IntervalSeconds
    }
}
finally {
    Write-MonitorLog ("MONITOR_STOP pid={0}" -f $PID)
}
