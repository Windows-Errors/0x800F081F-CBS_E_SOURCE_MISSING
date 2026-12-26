$root = 'H:\WindowsUpdate-EnterpriseClientSync-Feedback-2026-11-19'
$state = Join-Path $root '05-system-state'
New-Item -ItemType Directory -Force -Path $state | Out-Null

Get-Date -Format o | Set-Content (Join-Path $state 'capture-time-local.txt')
systeminfo /FO LIST | Out-File (Join-Path $state 'systeminfo.txt') -Encoding utf8
Get-CimInstance Win32_OperatingSystem | Format-List * | Out-File (Join-Path $state 'Win32_OperatingSystem.txt') -Encoding utf8
Get-CimInstance Win32_ComputerSystem | Format-List * | Out-File (Join-Path $state 'Win32_ComputerSystem.txt') -Encoding utf8
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' | Format-List * | Out-File (Join-Path $state 'CurrentVersion-registry.txt') -Encoding utf8

dism.exe /English /Online /Get-Packages /Format:Table | Out-File (Join-Path $state 'dism-online-get-packages.txt') -Encoding utf8
dism.exe /English /Online /Get-CurrentEdition | Out-File (Join-Path $state 'dism-online-current-edition.txt') -Encoding utf8
dism.exe /English /Online /Get-MountedWimInfo | Out-File (Join-Path $state 'dism-mounted-wim-info.txt') -Encoding utf8
dism.exe /English /Online /Get-Features /Format:Table | Out-File (Join-Path $state 'dism-online-features.txt') -Encoding utf8

Get-WindowsOptionalFeature -Online -ErrorAction SilentlyContinue |
  Where-Object FeatureName -match 'Sandbox|Containers|WorkFolders|VirtualMachine|Hyper-V' |
  Format-Table -AutoSize | Out-File (Join-Path $state 'optional-features-relevant.txt') -Encoding utf8
Get-WindowsCapability -Online -ErrorAction SilentlyContinue |
  Where-Object Name -match 'WorkFolders|Enterprise|Sandbox' |
  Format-Table -AutoSize | Out-File (Join-Path $state 'capabilities-relevant.txt') -Encoding utf8

Get-CimInstance Win32_UserProfile | Sort-Object LocalPath |
  Format-List * | Out-File (Join-Path $state 'Win32_UserProfile.txt') -Encoding utf8
Get-LocalUser | Format-List * | Out-File (Join-Path $state 'local-users.txt') -Encoding utf8
Get-ChildItem 'C:\Users' -Directory | Select-Object Name,FullName,CreationTime,LastWriteTime |
  Format-Table -AutoSize | Out-File (Join-Path $state 'user-directories.txt') -Encoding utf8
reg.exe export 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList' (Join-Path $state 'ProfileList.reg') /y | Out-File (Join-Path $state 'ProfileList-export.txt') -Encoding utf8

Get-Service -Name 'TrustedInstaller','CodexSandboxService.OpenAI.Codex' -ErrorAction SilentlyContinue |
  Format-List * | Out-File (Join-Path $state 'servicing-and-codex-services.txt') -Encoding utf8
Get-AppxPackage -AllUsers -Name 'OpenAI.Codex' -ErrorAction SilentlyContinue |
  Format-List * | Out-File (Join-Path $state 'OpenAI-Codex-AppX.txt') -Encoding utf8
Get-Process dism,dismhost,TiWorker,TrustedInstaller -ErrorAction SilentlyContinue |
  Format-List * | Out-File (Join-Path $state 'servicing-processes-after-stage.txt') -Encoding utf8

$pending = [ordered]@{}
$pending.CBS_RebootPending = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
$pending.WindowsUpdate_RebootRequired = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
$pending.PendingFileRenameOperations = Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations'
$pending | Format-List | Out-File (Join-Path $state 'pending-reboot-flags.txt') -Encoding utf8

Get-PSDrive C,H | Select-Object Name,Root,Used,Free | Format-Table -AutoSize |
  Out-File (Join-Path $state 'drive-space.txt') -Encoding utf8
