# Modernized, read-only servicing inventory derived from the historical collector.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$OutputDirectory,
    [switch]$IncludeProfileEvidence
)
$ErrorActionPreference = 'Stop'
# Supply an existing output directory (for example, a dedicated evidence directory).
# Use a fresh directory: existing evidence files are never overwritten.
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
function Save-State {
    param([string]$Name, [scriptblock]$Query)
    $path = Join-Path $destination $Name
    if (Test-Path -LiteralPath $path) { throw "Refusing to overwrite $path" }
    try {
        & $Query | Out-File -LiteralPath $path -Encoding utf8 -NoClobber
    } catch {
        # Keep a separate error record and make the failed capture explicit.
        $message = $_.Exception.Message
        $errorPath = Join-Path $destination ($Name + '.error.txt')
        $message | Out-File -LiteralPath $errorPath -Encoding utf8 -NoClobber
        Write-Warning "Capture failed: $Name"
    }
}
function Get-DismInventory {
    param([string[]]$Arguments, [switch]$OfflineInventory)
    $dism = Join-Path $env:SystemRoot 'System32/dism.exe'
    if ($OfflineInventory) { & $dism /English @Arguments 2>&1 }
    else { & $dism /English /Online @Arguments 2>&1 }
    "DISM exit code: $LASTEXITCODE"
}
Save-State 'capture-time-local.txt' { Get-Date -Format o }
Save-State 'os-version.txt' {
    Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' |
        Select-Object CurrentBuild, UBR, DisplayVersion, EditionID, InstallationType |
        Format-List
    Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture, BuildNumber | Format-List
}
Save-State 'dism-online-get-packages.txt' { Get-DismInventory -Arguments @('/Get-Packages','/Format:Table') }
Save-State 'dism-online-current-edition.txt' { Get-DismInventory -Arguments @('/Get-CurrentEdition') }
Save-State 'dism-mounted-wim-info.txt' { Get-DismInventory -OfflineInventory -Arguments @('/Get-MountedWimInfo') }
Save-State 'dism-online-features.txt' { Get-DismInventory -Arguments @('/Get-Features','/Format:Table') }
Save-State 'capabilities.txt' { Get-WindowsCapability -Online | Select-Object Name,State | Format-List }
Save-State 'servicing-services.txt' {
    Get-Service -Name 'TrustedInstaller','wuauserv','bits','cryptsvc' -ErrorAction SilentlyContinue |
        Select-Object Name,Status | Format-Table -AutoSize
}
Save-State 'servicing-processes.txt' {
    Get-Process -Name dism,dismhost,TiWorker,TrustedInstaller,MoUsoCoreWorker,SetupHost -ErrorAction SilentlyContinue |
        Select-Object ProcessName,Id,StartTime | Format-Table -AutoSize
}
Save-State 'pending-reboot-flags.txt' {
    [pscustomobject]@{
        CBS_RebootPending = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
        WindowsUpdate_RebootRequired = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
        PendingFileRenameOperations = [bool](Get-ItemPropertyValue -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue)
    } | Format-List
}
if ($IncludeProfileEvidence) {
    # Profile data and account details can identify individuals; keep private unless redacted.
    Save-State 'Win32_UserProfile.txt' { Get-CimInstance Win32_UserProfile | Select-Object SID,LocalPath,Loaded,Status | Format-List }
    Save-State 'local-users.txt' { Get-LocalUser | Select-Object Name,SID,Enabled | Format-Table -AutoSize }
}
Write-Output "Collection finished: review exit codes and any .error.txt files in $destination. This is not a health verdict."
