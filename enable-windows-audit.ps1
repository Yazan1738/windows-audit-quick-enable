# enable-windows-audit.ps1
<#
.SYNOPSIS
Enables core Windows Audit Policy categories and PowerShell logging (Script Block + Module)
to give SOC/blue teams the right telemetry (4624/4625/4672/4688, 4104, etc.).

.NOTES
- Run in an elevated PowerShell (Run as Administrator).
- Group Policy may override these settings on domain-joined machines.
- A reboot is recommended for consistency.
#>

Write-Host "==> Enabling core Audit Policy categories (success + failure) ..." -ForegroundColor Cyan
$categories = @(
  'Logon/Logoff',
  'Account Logon',
  'Account Management',
  'Policy Change',
  'Privilege Use'
)

foreach ($c in $categories) {
  auditpol /set /category:"$c" /success:enable /failure:enable | Out-Null
}

Write-Host "==> Enabling PowerShell Script Block + Module Logging via registry ..." -ForegroundColor Cyan

# Script Block Logging
New-Item -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging -Force | Out-Null
New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging `
  -Name EnableScriptBlockLogging -Value 1 -PropertyType DWord -Force | Out-Null

# Module Logging (log all modules; for production you may scope modules)
New-Item -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging -Force | Out-Null
New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging `
  -Name EnableModuleLogging -Value 1 -PropertyType DWord -Force | Out-Null

# Create/overwrite ModuleNames subkey with wildcard
$mlKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging\ModuleNames'
If (Test-Path $mlKey) { Remove-Item $mlKey -Recurse -Force }
New-Item -Path $mlKey -Force | Out-Null
New-ItemProperty -Path $mlKey -Name '*' -Value '*' -PropertyType String -Force | Out-Null

Write-Host "==> Done. Recommended: Restart the machine." -ForegroundColor Green
Write-Host "Verification tips:" -ForegroundColor Yellow
Write-Host "  - auditpol /get /category:* | more   (check Success/Failure = Enabled)"
Write-Host "  - Event Viewer → Applications and Services Logs → Microsoft → Windows → PowerShell → Operational (Event ID 4104)"
Write-Host "  - Security log will include 4624/4625/4672/4688, etc."
