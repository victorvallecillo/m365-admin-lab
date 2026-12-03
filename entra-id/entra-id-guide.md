# Microsoft Entra ID (Azure AD) — Configuration Guide

> These are lab notes using fictional example identities. No tenant or production configuration is included in this repository.  
> Example domain: `victorlab.onmicrosoft.com`

---

## Tenant Setup

### Getting a Free Developer Tenant
1. Go to [Microsoft 365 Developer Program](https://developer.microsoft.com/en-us/microsoft-365/dev-program)
2. Sign in with a Microsoft account → Join the program
3. Check the Developer Program dashboard for an eligible sandbox. Microsoft currently provisions qualifying subscriptions as instant sandboxes.
4. The original exercises used a preconfigured sandbox. Availability and eligibility change; see the current Microsoft guidance in the [lab README](../README.md).

> **Availability note:** Developer subscriptions are eligibility-based and legacy sandboxes are being retired. Current renewal and migration details are in the [lab README](../README.md); check Microsoft’s dashboard before relying on a sandbox for a long-running exercise.

---

## User Management

### Licence Assignment Strategy

Rather than assigning licences per user, Security Groups are used for licence management. This is best practice in production environments.

```
Security Group: LIC-M365-E5
├── All users who need full E5 licence
└── Licence assigned to group → propagates to all members
```

**How to set up group-based licensing:**
1. Entra ID → Groups → Select group → Licences → Assignments
2. Add Microsoft 365 E5 → Save

### User Naming Convention

| Role | UPN Format | Example |
|---|---|---|
| Regular user | firstname.lastname@victorlab.onmicrosoft.com | alice.johnson@victorlab... |
| Admin | adm-firstname@victorlab.onmicrosoft.com | adm-victor@victorlab... |
| Service account | svc-purpose@victorlab.onmicrosoft.com | svc-backup@victorlab... |

### Bulk User Creation via PowerShell

```powershell
# Connect to Microsoft Graph
Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All"

# New-MgUser requires a temporary password in plain text at request time.
# Read it without echoing, keep it in memory only, and force a change at sign-in.
$SecureTemp = Read-Host -Prompt "Temporary password for Alice Johnson" -AsSecureString
$PasswordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureTemp)
try {
    $TemporaryPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($PasswordPointer)
    $PasswordProfile = @{
        ForceChangePasswordNextSignIn = $true
        Password = $TemporaryPassword
    }

    New-MgUser `
        -DisplayName "Alice Johnson" `
        -GivenName "Alice" `
        -Surname "Johnson" `
        -UserPrincipalName "alice.johnson@victorlab.onmicrosoft.com" `
        -MailNickname "alice.johnson" `
        -PasswordProfile $PasswordProfile `
        -AccountEnabled `
        -Department "Sales" `
        -JobTitle "Sales Representative" `
        -UsageLocation "CH"
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($PasswordPointer)
    Remove-Variable TemporaryPassword, SecureTemp, PasswordProfile -ErrorAction SilentlyContinue
}
```

### Bulk creation from CSV

Use one-time temporary passwords, entered at the prompt per user. Do not save credentials in the CSV, source code, transcript, or ticket. The Graph request necessarily holds the password briefly in memory; limit execution to a test tenant and immediately force the user to change it.


```powershell
Import-Csv "users.csv" | ForEach-Object {
    $Upn = "$($_.FirstName.ToLower()).$($_.LastName.ToLower())@victorlab.onmicrosoft.com"
    $SecureTemp = Read-Host -Prompt "Temporary password for $Upn" -AsSecureString
    $PasswordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureTemp)
    try {
        $TemporaryPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($PasswordPointer)
        $PasswordProfile = @{ ForceChangePasswordNextSignIn = $true; Password = $TemporaryPassword }
        New-MgUser `
            -DisplayName "$($_.FirstName) $($_.LastName)" `
            -GivenName $_.FirstName `
            -Surname $_.LastName `
            -UserPrincipalName $Upn `
            -MailNickname "$($_.FirstName.ToLower()).$($_.LastName.ToLower())" `
            -PasswordProfile $PasswordProfile `
            -AccountEnabled `
            -Department $_.Department `
            -JobTitle $_.Title `
            -UsageLocation "CH"
        Write-Host "Created: $Upn"
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($PasswordPointer)
        Remove-Variable TemporaryPassword, SecureTemp, PasswordProfile -ErrorAction SilentlyContinue
    }
}
```

---

## Role Assignments

### Principle of Least Privilege

No user has Global Administrator rights except the emergency break-glass account. All admin tasks are performed through scoped roles.

| Role | Assigned To | Justification |
|---|---|---|
| Global Administrator | adm-breakglass@victorlab | Emergency only — MFA exempt, monitored |
| User Administrator | adm-victor@victorlab | Day-to-day user management |
| Helpdesk Administrator | adm-helpdesk@victorlab | Password resets only |
| Security Reader | adm-victor@victorlab | View security alerts without making changes |
| Intune Administrator | adm-victor@victorlab | Device management |
| Exchange Administrator | adm-victor@victorlab | Mailbox management |

### Assign Role via PowerShell

```powershell
# Get the role definition ID
$Role = Get-MgDirectoryRole | Where-Object { $_.DisplayName -eq "User Administrator" }

# If role not yet activated, activate it first
$RoleTemplate = Get-MgDirectoryRoleTemplate | Where-Object { $_.DisplayName -eq "User Administrator" }
$Role = New-MgDirectoryRole -RoleTemplateId $RoleTemplate.Id

# Assign role to user
$User = Get-MgUser -Filter "UserPrincipalName eq 'adm-victor@victorlab.onmicrosoft.com'"
New-MgDirectoryRoleMember -DirectoryRoleId $Role.Id -BodyParameter @{ "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($User.Id)" }
```

---

## Group Management

### Group Types Used

| Type | Use Case | Notes |
|---|---|---|
| Microsoft 365 Group | Teams, SharePoint, Exchange | Has mailbox, Teams site, SharePoint |
| Security Group | Licence, Conditional Access, app access | No mailbox |
| Distribution Group | Email distribution lists | Legacy — prefer M365 Groups |
| Dynamic Group | Auto-assign based on attributes | Requires P1 licence |

### Dynamic Group Example

Automatically add all Sales users to the Sales group:

```
Group Type: Security
Membership type: Dynamic User

Dynamic membership rule:
  user.department -eq "Sales"
```

```powershell
New-MgGroup `
    -DisplayName "Sales-Dynamic" `
    -MailNickname "sales-dynamic" `
    -GroupTypes @("DynamicMembership") `
    -MembershipRule '(user.department -eq "Sales")' `
    -MembershipRuleProcessingState "On" `
    -SecurityEnabled `
    -MailEnabled:$false
```

---

## Self-Service Password Reset (SSPR)

**Configuration:**

1. Entra ID → Password reset → Properties
2. Self service password reset enabled: **Selected** (specific group)
3. Select group: `GRP-SSPR-Enabled`
4. Authentication methods required: **2**
5. Methods available: Mobile app notification, Email, Mobile phone

**Why SSPR matters in helpdesk:** Reduces password reset tickets significantly. In a 500-person org, SSPR can eliminate 30-40% of routine helpdesk calls.

---

## Audit Logs & Monitoring

```powershell
# Get all sign-in logs (last 24h)
Connect-MgGraph -Scopes "AuditLog.Read.All"
Get-MgAuditLogSignIn -Filter "createdDateTime ge $((Get-Date).AddHours(-24).ToString('o'))" |
    Select-Object UserDisplayName, AppDisplayName, IPAddress, Status |
    Format-Table

# Get failed sign-ins only
Get-MgAuditLogSignIn -Filter "status/errorCode ne 0" |
    Select-Object UserDisplayName, Status, Location |
    Format-Table

# Export to CSV
Get-MgAuditLogSignIn | Export-Csv "signin-audit.csv" -NoTypeInformation
```
