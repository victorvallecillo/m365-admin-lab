# ☁️ Microsoft 365 Admin Lab

Hands-on practice in a Microsoft 365 E5 Developer sandbox, documenting lab configurations for Entra ID, Exchange Online, Microsoft Intune, and Conditional Access. Built to demonstrate practical M365 admin skills for IT Support and Systems Administration roles.

> **Portfolio project:** Microsoft 365 administration · Google IT Support Professional Certificate · CS50 Harvard  
> **Tenant:** Microsoft 365 Developer Program (E5 sandbox — 25 users, all M365 services)  
> **Tenant domain:** victorlab.onmicrosoft.com

---

## 🗂️ What's Documented Here

```
m365-admin-lab/
├── entra-id/
│   └── entra-id-guide.md          # User mgmt, roles, groups, SSPR, audit logs
├── conditional-access/
│   └── conditional-access-policies.md  # 6 CA policies with full config + rationale
├── exchange/
│   └── exchange-online-guide.md   # Mailboxes, shared mailboxes, transport rules, JML
├── intune/
│   └── intune-guide.md            # Compliance, config profiles, app deployment, MAM
└── support-cases/
    ├── microsoft-365-sign-in.md
    ├── new-starter-access.md
    └── compliant-device-access.md
```

---

## 🏗️ Tenant Architecture

### Users Created

| User | Role | Licence |
|---|---|---|
| adm-victor@victorlab | User Administrator, Intune Admin, Exchange Admin | E5 |
| adm-breakglass@victorlab | Emergency Global Admin (CA excluded) | None |
| adm-helpdesk@victorlab | Helpdesk Administrator | E5 |
| alice.johnson@victorlab | Sales Representative | E5 |
| bob.martinez@victorlab | HR Manager | E5 |
| sarah.miller@victorlab | Finance Analyst | E5 |
| thomas.weber@victorlab | IT Technician | E5 |

### Groups

| Group | Type | Members / Rule |
|---|---|---|
| GRP-All-Users | Microsoft 365 | All licensed users |
| GRP-Sales | Security (Dynamic) | department eq "Sales" |
| GRP-HR | Security | Manual — HR users |
| GRP-IT | Security | Manual — IT staff |
| GRP-SSPR-Enabled | Security | All users — SSPR |
| LIC-M365-E5 | Security | All users — licence assignment |

---

## ✅ Configurations Completed

### Entra ID
- [x] User accounts with department, title, manager attributes
- [x] Role assignments following least privilege (no unnecessary Global Admins)
- [x] Security groups — static and dynamic membership
- [x] Group-based licence assignment
- [x] Self-Service Password Reset (SSPR) configured for all users
- [x] Bulk user creation via Microsoft Graph PowerShell
- [x] Audit log monitoring and export

### Conditional Access
- [x] CA001 — Require MFA for all users
- [x] CA002 — Block legacy authentication protocols
- [x] CA003 — Require compliant device for M365 apps (Report-only)
- [x] CA004 — Block high-risk sign-ins (Identity Protection)
- [x] CA005 — Restrict access from untrusted countries (Report-only)
- [x] CA006 — Require MFA + compliant device for admin roles
- [x] Break-glass account properly excluded from all policies
- [x] Named locations configured (Switzerland, Spain)

### Exchange Online
- [x] Shared mailboxes: itsupport@, hr@, info@
- [x] Distribution groups with external sender configuration
- [x] Transport rules: disclaimer, keyword blocking, compliance BCC
- [x] Mailbox audit logging enabled
- [x] Complete Joiner/Mover/Leaver process documented and scripted
- [x] Mailbox forwarding and auto-reply for leavers

### Microsoft Intune
- [x] Windows compliance policy (BitLocker, Defender, password, OS version)
- [x] iOS compliance policy (jailbreak detection, encryption)
- [x] Windows configuration profiles (security baseline, OneDrive KFM, restrictions)
- [x] Microsoft 365 Apps deployment (Word, Excel, PowerPoint, Outlook, Teams)
- [x] iOS App Protection Policy for BYOD
- [x] Device inventory reporting via Graph PowerShell

---

## Support scenarios

These are simulated exercises for the developer sandbox. They use fictional users and contain no production incidents or personal data.

- [Microsoft 365 sign-in issue](support-cases/microsoft-365-sign-in.md) — trace an access failure through Entra ID and Conditional Access.
- [New starter cannot access Microsoft 365](support-cases/new-starter-access.md) — check the account, group-based licensing, mailbox, and device setup.
- [Admin blocked by device compliance](support-cases/compliant-device-access.md) — use the sign-in and Intune records to find the cause without weakening access policies.

---

## 🔑 Key Skills Demonstrated

| Skill | Where |
|---|---|
| Identity & Access Management | Entra ID guide — users, roles, groups |
| Zero Trust implementation | Conditional Access — 6 policies with rationale |
| Email administration | Exchange — mailboxes, transport rules, JML process |
| Device management (MDM/MAM) | Intune — compliance, config profiles, app deployment |
| PowerShell automation | All guides — scripted every manual task |
| Security best practices | Break-glass accounts, least privilege, MFA enforcement |
| Documentation | Every decision explained with business justification |

---

## 🚀 Reproducing This Lab

### Get a Free Developer Tenant

1. Go to [Microsoft 365 Developer Program](https://developer.microsoft.com/en-us/microsoft-365/dev-program)
2. Sign up → Choose **Instant Sandbox** (pre-populated with 25 users)
3. Receive admin credentials for a free `*.onmicrosoft.com` tenant
4. Licence: Microsoft 365 E5 — includes Entra ID P2, Intune, Defender, Exchange Online

> **Free renewal:** Microsoft renews the subscription every 90 days automatically when you show development activity (API calls, Graph Explorer use, admin portal activity).

### Install Required PowerShell Modules

```powershell
# Microsoft Graph (for Entra ID, Intune)
Install-Module Microsoft.Graph -Force

# Exchange Online
Install-Module ExchangeOnlineManagement -Force

# Verify
Get-Module -ListAvailable -Name Microsoft.Graph, ExchangeOnlineManagement
```

### Connect to Services

```powershell
# Entra ID + Intune via Graph
Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "Policy.ReadWrite.ConditionalAccess", "DeviceManagementManagedDevices.ReadWrite.All"

# Exchange Online
Connect-ExchangeOnline -UserPrincipalName adm-victor@victorlab.onmicrosoft.com
```

---

## 📚 References

- [Microsoft Learn — M365 Admin documentation](https://learn.microsoft.com/en-us/microsoft-365/admin/)
- [Microsoft Entra ID documentation](https://learn.microsoft.com/en-us/entra/identity/)
- [Intune documentation](https://learn.microsoft.com/en-us/mem/intune/)
- [Conditional Access documentation](https://learn.microsoft.com/en-us/entra/identity/conditional-access/)
- [Exchange Online PowerShell](https://learn.microsoft.com/en-us/powershell/exchange/exchange-online-powershell)
- Google IT Support Professional Certificate — Coursera
- Microsoft 365 Certified: Fundamentals (MS-900) — study material

---

*This lab is actively expanded as new M365 features are tested. Next planned topics: Microsoft Defender for Endpoint integration, Autopilot deployment simulation, and SharePoint Online administration.*
