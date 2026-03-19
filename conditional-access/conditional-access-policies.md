# Conditional Access Policies — Configuration & Design

> Conditional Access is the Zero Trust enforcement layer in Entra ID.
> It evaluates signals (user, device, location, app) before granting access.

---

## Zero Trust Model Applied

```
Every access request evaluated against:
  WHO is requesting?     (user identity, role, risk score)
  WHAT are they accessing? (app, data sensitivity)
  WHERE from?            (location, IP, country)
  HOW?                   (device compliance, browser vs app)
  WHEN?                  (outside business hours = higher scrutiny)
```

---

## Policies Configured

### Policy 1: Require MFA for All Users

**Purpose:** Baseline MFA for every sign-in.  
**Mode:** Report-only first → Enabled after testing.

```
Name: CA001 - Require MFA - All Users
State: Enabled

Assignments:
  Users: All users
  Exclude: adm-breakglass@victorlab (emergency account must never be locked out)
  Cloud apps: All cloud apps

Conditions:
  (none — applies always)

Access controls → Grant:
  Require multi-factor authentication ✓
  Require all the selected controls
```

---

### Policy 2: Block Legacy Authentication

**Purpose:** Legacy protocols (IMAP, POP3, SMTP AUTH, older Office clients) don't support MFA — they're a major attack vector.

```
Name: CA002 - Block Legacy Authentication
State: Enabled

Assignments:
  Users: All users
  Exclude: svc-legacy-email@victorlab (if a service account needs legacy)
  Cloud apps: All cloud apps

Conditions:
  Client apps:
    Exchange ActiveSync clients ✓
    Other clients ✓

Access controls → Grant:
  Block access ✓
```

> **Impact in real environments:** Blocking legacy auth reduces password spray attacks dramatically. Microsoft reports >99% of password spray attacks use legacy auth.

---

### Policy 3: Require Compliant Device for M365 Apps

**Purpose:** Only allow access to email and SharePoint from Intune-managed, compliant devices.

```
Name: CA003 - Require Compliant Device - M365 Apps
State: Report-only (testing phase)

Assignments:
  Users: All users
  Exclude: adm-breakglass
  Cloud apps:
    Office 365 (includes Exchange, SharePoint, Teams)

Conditions:
  Device platforms: Windows, iOS, Android, macOS

Access controls → Grant:
  Require device to be marked as compliant ✓
  OR
  Require Microsoft Entra hybrid joined device ✓
  (Require one of the selected controls)
```

---

### Policy 4: Block High-Risk Sign-ins

**Purpose:** Automatically block sign-ins flagged as high risk by Entra ID Identity Protection.  
**Requires:** Entra ID P2 licence (included in E5 developer tenant).

```
Name: CA004 - Block High Risk Sign-ins
State: Enabled

Assignments:
  Users: All users
  Exclude: adm-breakglass
  Cloud apps: All cloud apps

Conditions:
  Sign-in risk: High ✓

Access controls → Grant:
  Block access ✓
```

---

### Policy 5: Restrict Access from Untrusted Locations

**Purpose:** Employees should primarily work from known locations. Flag or block access from unexpected countries.

```
Name: CA005 - Block Untrusted Countries
State: Report-only

Step 1: Create Named Location
  Entra ID → Security → Conditional Access → Named Locations
  New: "Trusted Countries"
  Countries: Switzerland, Spain (Victor's locations)

Assignments:
  Users: All users
  Exclude: adm-breakglass
  Cloud apps: All cloud apps

Conditions:
  Locations:
    Include: Any location
    Exclude: Trusted Countries (named location above)

Access controls → Grant:
  Block access ✓
```

---

### Policy 6: Require MFA for Admin Roles

**Purpose:** Admin accounts face higher risk. Require MFA and compliant device for any admin portal access — separate from the all-users policy for clarity.

```
Name: CA006 - Require MFA + Compliant Device - Admins
State: Enabled

Assignments:
  Users → Directory roles:
    Global Administrator
    User Administrator
    Security Administrator
    Exchange Administrator
    Intune Administrator
  Exclude: adm-breakglass
  Cloud apps: Microsoft Admin Portals

Access controls → Grant:
  Require multi-factor authentication ✓
  Require device to be marked as compliant ✓
  Require all the selected controls
```

---

## Named Locations

| Name | Type | Contents |
|---|---|---|
| Trusted Countries | Countries | Switzerland, Spain |
| Office Network | IP Range | 203.0.113.0/24 (example — replace with real office IP) |
| Blocked Countries | Countries | High-risk countries for the organisation |

---

## Testing Conditional Access Policies

### What-If Tool

Before enabling a policy, use the CA What-If tool to simulate:

1. Entra ID → Security → Conditional Access → What If
2. Enter: User, App, IP address, Device platform
3. Review which policies would apply and what actions they'd trigger

### Report-Only Mode

All new policies should start in **Report-only** mode:
- Policy evaluates every sign-in but doesn't block anything
- Results visible in Sign-in logs → Conditional Access column
- After 2-4 weeks of monitoring with no unexpected blocks → Enable

```powershell
# Check CA policy results in sign-in logs
Get-MgAuditLogSignIn -Filter "createdDateTime ge $((Get-Date).AddDays(-7).ToString('o'))" |
    Select-Object UserDisplayName, ConditionalAccessStatus, AppliedConditionalAccessPolicies |
    Format-Table
```

---

## Emergency Break-Glass Account

**Critical:** Always maintain a break-glass account excluded from ALL Conditional Access policies. If MFA or CA policies break, this account allows recovery.

**Configuration:**
- Separate from normal admin accounts
- Very strong password (25+ chars) stored in physical secure location
- Not assigned any licences (to avoid accidental use)
- Excluded from every CA policy
- Alert configured: any sign-in triggers immediate notification to security team

```powershell
# Monitor break-glass usage — run as scheduled task or Logic App
$BreakGlass = "adm-breakglass@victorlab.onmicrosoft.com"
$RecentLogins = Get-MgAuditLogSignIn -Filter "userPrincipalName eq '$BreakGlass'"
if ($RecentLogins) {
    Write-Warning "ALERT: Break-glass account used at $(($RecentLogins[0]).CreatedDateTime)"
    # Send email alert...
}
```
