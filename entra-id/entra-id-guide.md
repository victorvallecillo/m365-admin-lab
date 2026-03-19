# Microsoft Entra ID (Azure AD) — Configuration Guide

> All configurations performed in the Microsoft 365 Developer Tenant.  
> Tenant domain: `victorlab.onmicrosoft.com`

---

## Tenant Setup

### Getting a Free Developer Tenant
1. Go to [Microsoft 365 Developer Program](https://developer.microsoft.com/en-us/microsoft-365/dev-program)
2. Sign in with a Microsoft account → Join the program
3. Set up E5 sandbox → Instant sandbox (pre-populated with users) or Configurable
4. **Instant sandbox** was used here — comes with 25 pre-licensed users

> **Tip:** The E5 subscription renews automatically every 90 days as long as you show active development activity. Using Graph Explorer counts as activity.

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

# Create a user
$PasswordProfile = @{
    ForceChangePasswordNextSignIn = $true
    Password = "TempPass@2024!"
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
```

### Bulk creation from CSV

```powershell
Import-Csv "users.csv" | ForEach-Object {
    $PP = @{ ForceChangePasswordNextSignIn = $true; Password = "Welcome@2024!" }
    New-MgUser `
        -DisplayName "$($_.FirstName) $($_.LastName)" `
        -GivenName $_.FirstName `
        -Surname $_.LastName `
        -UserPrincipalName "$($_.FirstName.ToLower()).$($_.LastName.ToLower())@victorlab.onmicrosoft.com" `
        -MailNickname "$($_.FirstName.ToLower()).$($_.LastName.ToLower())" `
        -PasswordProfile $PP `
        -AccountEnabled `
        -Department $_.Department `
        -JobTitle $_.Title `
        -UsageLocation "CH"
    Write-Host "Created: $($_.FirstName) $($_.LastName)"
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
