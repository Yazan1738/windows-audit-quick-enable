# Windows Audit Quick‑Enable (PowerShell)

Enable core Windows **Audit Policy** + **PowerShell Script Block/Module Logging** in one go.
Useful for SOC labs, SIEM testing, and baseline detections (4624/4625/4672/4688, 4104).

## Files
- `enable-windows-audit.ps1` — the script.
- `images/` — proof screenshots you can include in your post/repo:
  - `4104.png`
  - `auditpol.png`

## How to run
1. Open **PowerShell as Administrator**.
2. Execute:
   ```powershell
   Set-ExecutionPolicy Bypass -Scope Process -Force
   .\\enable-windows-audit.ps1
   ```
3. (Optional) Restart Windows for consistency.

## Verify
Run:
```powershell
auditpol /get /category:"Logon/Logoff"
auditpol /get /category:"Account Logon"
auditpol /get /category:"Account Management"
auditpol /get /category:"Policy Change"
auditpol /get /category:"Privilege Use"

Get-WinEvent -LogName "Microsoft-Windows-PowerShell/Operational" -Max 5 |
  Select-Object TimeCreated, Id, @{n='Snippet';e={$_.Message.Substring(0, [Math]::Min(200,$_.Message.Length))}}
```
**Event Viewer path:**  
`Applications and Services Logs → Microsoft → Windows → PowerShell → Operational` (look for **Event ID 4104**).

## What you should see
- Security log contains **4624/4625/4672/4688** events.
- PowerShell Operational log contains **4104** entries.
- Screenshot: `images/4104.png`
- Screenshot: `images/auditpol.png`

## MITRE
- T1059.001 (PowerShell), T1078/T1110 (logon patterns)

---

**Credits:** made quickly for blue‑team enablement. Use/modify/share.
