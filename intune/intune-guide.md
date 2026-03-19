# Microsoft Intune — Device Management Guide

> Mobile Device Management (MDM) and Mobile Application Management (MAM)
> configured in the M365 E5 developer tenant.

---

## Architecture Overview

```
Intune manages:
  ├── Windows 10/11 (MDM enrolled)
  ├── iOS/iPadOS (MDM or MAM)
  ├── Android (MDM or MAM)
  └── macOS (MDM enrolled)

Policies deployed:
  ├── Compliance Policies (is the device healthy?)
  ├── Configuration Profiles (how should the device be configured?)
  ├── App Protection Policies (protect data in managed apps)
  └── App Deployment (push apps silently)
```

---

## Device Enrollment

### Windows Autopilot (Zero-Touch Provisioning)

In a production environment, new Windows devices are pre-registered in Autopilot by the manufacturer or reseller. When the device first powers on, it automatically:
1. Connects to Entra ID
2. Enrolls in Intune
3. Receives all policies and apps
4. Is ready for the user — no IT hands-on required

**Lab simulation:**

```powershell
# Get Autopilot hardware hash from an existing device
Install-Script -Name Get-WindowsAutoPilotInfo -Force
Get-WindowsAutoPilotInfo -OutputFile "autopilot-hash.csv"

# Upload hash to Intune
# Intune → Devices → Windows → Windows Enrollment → Devices → Import
```

### Manual Enrollment (for lab testing)

**Windows 10/11:**
1. Settings → Accounts → Access work or school → Connect
2. Sign in with: `alice.johnson@victorlab.onmicrosoft.com`
3. Select: Join this device to Microsoft Entra ID
4. Device automatically enrolls in Intune

**Verify enrollment:**
```powershell
# On the enrolled device
dsregcmd /status | Select-String "AzureADJoined", "MDMUrl"
```

---

## Compliance Policies

Compliance policies define what "healthy" means for a device. Used by Conditional Access (CA003) to block non-compliant devices.

### Windows Compliance Policy

```
Name: WIN-Compliance-Baseline
Platform: Windows 10 and later

Settings:
  Device Health:
    Require BitLocker: Yes
    Require Secure Boot: Yes
    Require code integrity: Yes

  Device Properties:
    Minimum OS version: 10.0.19041 (Windows 10 2004+)
    Maximum OS version: (leave blank)

  System Security:
    Require a password to unlock mobile devices: Yes
    Required password type: Alphanumeric
    Minimum password length: 8
    Password expiration (days): 90
    Number of previous passwords to prevent reuse: 5
    Encryption of data storage on device: Yes
    Firewall: Yes
    Antivirus: Yes
    Antispyware: Yes
    Microsoft Defender Antimalware: Yes
    Microsoft Defender Antimalware minimum version: 4.18

  Actions for noncompliance:
    Day 0: Mark device non-compliant
    Day 3: Send email to user
    Day 7: Retire device (remove company data)
```

### iOS Compliance Policy

```
Name: iOS-Compliance-Baseline
Platform: iOS/iPadOS

Settings:
  Device Health:
    Jailbroken devices: Block

  System Security:
    Require a password: Yes
    Minimum password length: 6
    Maximum minutes of inactivity before password required: 5
    Password expiration: 90
    Encryption of data storage on device: Yes

  Microsoft Defender for Endpoint:
    Require device to be at or under the machine risk score: Low
```

---

## Configuration Profiles

Configuration profiles push settings to enrolled devices automatically.

### Windows — Security Baseline

```
Name: WIN-Security-Baseline
Profile type: Settings Catalog

Settings applied:
  Windows Security:
    Turn on Windows Defender Firewall (Domain): Yes
    Turn on Windows Defender Firewall (Private): Yes
    Turn on Windows Defender Firewall (Public): Yes

  BitLocker:
    Require device encryption: Yes
    Allow standard user encryption: Yes

  Windows Hello for Business:
    Use Windows Hello for Business: Yes
    Minimum PIN length: 6
    Require lowercase letters in PIN: Allowed
    Require uppercase letters in PIN: Allowed
    Use a Trusted Platform Module (TPM): Yes

  Defender:
    Cloud-delivered protection level: High
    Submit samples consent: Send safe samples automatically
    Real-time protection: Yes
```

### Windows — Restrict Control Panel

```
Name: WIN-Restrict-ControlPanel-StandardUsers
Profile type: Administrative Templates

Target: Users in GRP-Sales and GRP-HR (not IT)

Settings:
  Control Panel → Prohibit access to Control Panel and PC Settings: Enabled
  System → Prevent access to the command prompt: Enabled
  System → Prevent access to registry editing tools: Enabled
```

### Windows — OneDrive Known Folder Move

Automatically backs up Desktop, Documents, and Pictures to OneDrive:

```
Name: WIN-OneDrive-KFM
Profile type: Settings Catalog → OneDrive

Settings:
  Silently move Windows known folders to OneDrive: Enabled
    Tenant ID: [your tenant ID]
  Silently sign in users to the OneDrive sync app: Enabled
  Prevent users from redirecting their Windows known folders to their PC: Enabled
```

---

## App Deployment

### Deploy Microsoft 365 Apps (Office)

```
Intune → Apps → Windows → Add → Microsoft 365 Apps for Windows 10 and later

Configuration:
  Suite name: Microsoft 365 Apps (Standard)
  Apps included: Word, Excel, PowerPoint, Outlook, Teams, OneNote
  Update channel: Monthly Enterprise Channel
  Architecture: 64-bit
  Accept Microsoft Software License Terms: Yes

Assignment:
  Required: GRP-All-Devices (deploy to everyone)
```

### Deploy via PowerShell Script

```powershell
# Example: Deploy 7-Zip silently via Intune PowerShell script
# Script runs as SYSTEM on enrolled devices

$installer = "https://www.7-zip.org/a/7z2301-x64.msi"
$output = "$env:TEMP\7zip.msi"
Invoke-WebRequest -Uri $installer -OutFile $output
Start-Process msiexec.exe -ArgumentList "/i $output /quiet /norestart" -Wait
Remove-Item $output
```

---

## App Protection Policies (MAM)

App Protection Policies protect company data in apps WITHOUT requiring full device enrollment. Useful for BYOD (personal phones).

### iOS App Protection Policy

```
Name: iOS-APP-M365
Platform: iOS/iPadOS
Apps: Microsoft 365 apps (Outlook, Teams, Word, Excel, OneDrive)

Data Protection:
  Backup org data to iTunes/iCloud backups: Block
  Send org data to other apps: Policy managed apps only
  Receive data from other apps: Policy managed apps only
  Save copies of org data: Block (OneDrive for Business only)
  Restrict cut/copy/paste with other apps: Policy managed apps with paste in

  Encrypt org data: Yes
  Sync policy managed app data with native apps: Block

Access requirements:
  PIN for access: Require
  PIN type: Numeric
  PIN attempts before reset: 5
  Fingerprint instead of PIN: Allow

Conditional launch:
  Max PIN attempts: 5 → Reset PIN
  Offline grace period: 720 minutes → Block access
  Jailbroken/rooted devices: Block access
```

---

## Monitoring & Reporting

```powershell
# Connect to Intune via Graph
Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All"

# Get all enrolled devices
Get-MgDeviceManagementManagedDevice |
    Select-Object DeviceName, OperatingSystem, OsVersion, ComplianceState, LastSyncDateTime |
    Format-Table

# Non-compliant devices
Get-MgDeviceManagementManagedDevice -Filter "complianceState eq 'noncompliant'" |
    Select-Object DeviceName, UserDisplayName, ComplianceState, LastSyncDateTime

# Export device inventory
Get-MgDeviceManagementManagedDevice |
    Select-Object DeviceName, SerialNumber, OperatingSystem, OsVersion,
                  UserDisplayName, ComplianceState, EnrolledDateTime |
    Export-Csv "device-inventory.csv" -NoTypeInformation
```

---

## Key Concepts for Interview/Reference

| Concept | Explanation |
|---|---|
| MDM vs MAM | MDM manages the whole device; MAM manages only apps (better for BYOD) |
| Compliance vs Configuration | Compliance = is the device healthy? Configuration = how should it be set up? |
| Conditional Access integration | Non-compliant device → CA blocks access to M365 automatically |
| Autopilot | Zero-touch Windows provisioning — device shipped directly to user |
| Co-management | Running Intune alongside SCCM (ConfigMgr) during transition |
| Known Folder Move | Silently backs up user folders to OneDrive without user action |
