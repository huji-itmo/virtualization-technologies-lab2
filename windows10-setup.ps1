$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path C:\Lab2 -Force | Out-Null
Start-Transcript -Path C:\Lab2\setup.log -Append
$seed = (Get-Volume -FileSystemLabel LAB2SEED).DriveLetter + ':'
& pnputil.exe /add-driver "$seed\vioserial\*.inf" /install
if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 3010) {
    throw "Virtio serial driver installation failed: $LASTEXITCODE"
}
$agent = Start-Process msiexec.exe -ArgumentList "/i `"$seed\qemu-ga-x86_64.msi`" /qn /norestart /l*v C:\Lab2\qemu-agent-install.log" -Wait -PassThru
if ($agent.ExitCode -ne 0 -and $agent.ExitCode -ne 3010) {
    throw "QEMU agent installation failed: $($agent.ExitCode)"
}
Set-Service QEMU-GA -StartupType Automatic
Start-Service QEMU-GA
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -Value 1
Enable-NetFirewallRule -DisplayGroup 'Remote Desktop'
Add-LocalGroupMember -Group 'Remote Desktop Users' -Member vboxuser -ErrorAction SilentlyContinue
Set-Service TermService -StartupType Automatic
Start-Service TermService
Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name AutoAdminLogon -Value '0'
Remove-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name DefaultPassword -ErrorAction SilentlyContinue
Get-ComputerInfo -Property WindowsProductName,WindowsVersion,OsName
Get-Service QEMU-GA,TermService
Write-Output 'LAB2_SETUP_COMPLETE'
Stop-Transcript
