# Exchange Online Administration — Configuration Guide

---

## Connect to Exchange Online

```powershell
# Install module (once)
Install-Module -Name ExchangeOnlineManagement -Force

# Connect
Connect-ExchangeOnline -UserPrincipalName adm-victor@victorlab.onmicrosoft.com

# Verify connection
Get-EXOMailbox | Select-Object DisplayName, UserPrincipalName | Format-Table
```

---

## Mailbox Management

### Shared Mailboxes

Shared mailboxes don't consume a licence (up to 50GB). Used for team inboxes like `support@`, `info@`, `hr@`.

```powershell
# Create shared mailbox
New-Mailbox -Shared `
    -Name "IT Support" `
    -DisplayName "IT Support" `
    -Alias "itsupport" `
    -PrimarySmtpAddress "itsupport@victorlab.onmicrosoft.com"

# Grant Full Access (open the mailbox)
Add-MailboxPermission `
    -Identity "itsupport@victorlab.onmicrosoft.com" `
    -User "adm-victor@victorlab.onmicrosoft.com" `
    -AccessRights FullAccess `
    -InheritanceType All

# Grant Send As (send as that address)
Add-RecipientPermission `
    -Identity "itsupport@victorlab.onmicrosoft.com" `
    -Trustee "adm-victor@victorlab.onmicrosoft.com" `
    -AccessRights SendAs

# List all shared mailboxes
Get-Mailbox -RecipientTypeDetails SharedMailbox |
    Select-Object DisplayName, PrimarySmtpAddress, ProhibitSendReceiveQuota
```

### Mailbox Quotas

```powershell
# Check current quota
Get-Mailbox -Identity "alice.johnson@victorlab.onmicrosoft.com" |
    Select-Object DisplayName, ProhibitSendQuota, ProhibitSendReceiveQuota, IssueWarningQuota

# Set custom quota (requires E3/E5 — Exchange Online P1 only allows defaults)
Set-Mailbox -Identity "alice.johnson@victorlab.onmicrosoft.com" `
    -IssueWarningQuota 45GB `
    -ProhibitSendQuota 49GB `
    -ProhibitSendReceiveQuota 50GB `
    -UseDatabaseQuotaDefaults $false
```

### Mailbox Forwarding (Leavers Process)

```powershell
# Forward leaver's email to their manager for 30 days
Set-Mailbox -Identity "leaver@victorlab.onmicrosoft.com" `
    -ForwardingSmtpAddress "manager@victorlab.onmicrosoft.com" `
    -DeliverToMailboxAndForward $false  # Don't keep a copy in leaver's mailbox

# Set Out of Office for leaver
Set-MailboxAutoReplyConfiguration `
    -Identity "leaver@victorlab.onmicrosoft.com" `
    -AutoReplyState Enabled `
    -InternalMessage "This employee has left the company. Please contact their manager." `
    -ExternalMessage "This employee has left the company. Please contact support@victorlab.onmicrosoft.com."

# After 30 days: disable and convert to shared mailbox
Set-Mailbox -Identity "leaver@victorlab.onmicrosoft.com" -Type Shared
Disable-Mailbox -Identity "leaver@victorlab.onmicrosoft.com"
```

---

## Distribution Lists & Groups

```powershell
# Create distribution group (email list)
New-DistributionGroup `
    -Name "All Staff" `
    -Alias "allstaff" `
    -PrimarySmtpAddress "allstaff@victorlab.onmicrosoft.com" `
    -MemberJoinRestriction Closed `
    -MemberDepartRestriction Closed

# Add members
Add-DistributionGroupMember -Identity "allstaff" -Member "alice.johnson@victorlab.onmicrosoft.com"

# Allow external senders (for public-facing lists)
Set-DistributionGroup -Identity "allstaff" -RequireSenderAuthenticationEnabled $false

# List all groups and member count
Get-DistributionGroup | ForEach-Object {
    $count = (Get-DistributionGroupMember $_.Identity).Count
    [PSCustomObject]@{ Name=$_.Name; Email=$_.PrimarySmtpAddress; Members=$count }
} | Format-Table
```

---

## Mail Flow Rules (Transport Rules)

### Example 1: Add Disclaimer to External Emails

```powershell
New-TransportRule `
    -Name "External Email Disclaimer" `
    -SentToScope NotInOrganization `
    -ApplyHtmlDisclaimerLocation Append `
    -ApplyHtmlDisclaimerText "<p style='font-size:11px;color:gray'>This email and any attachments are confidential. If you received this in error, please notify the sender immediately.</p>" `
    -ApplyHtmlDisclaimerFallbackAction Wrap
```

### Example 2: Block Emails with Sensitive Keywords

```powershell
New-TransportRule `
    -Name "Block Sensitive Data - External" `
    -SentToScope NotInOrganization `
    -SubjectOrBodyContainsWords "confidential", "internal only", "do not distribute" `
    -RejectMessageReasonText "This message contains potentially sensitive content and has been blocked. Contact IT if this is an error." `
    -RejectMessageEnhancedStatusCode "5.7.1"
```

### Example 3: Redirect Compliance Copies

```powershell
# BCC all external emails to compliance mailbox
New-TransportRule `
    -Name "Compliance BCC - External Emails" `
    -SentToScope NotInOrganization `
    -BlindCopyTo "compliance@victorlab.onmicrosoft.com"
```

---

## Mailbox Audit & Reporting

```powershell
# Enable mailbox auditing (enabled by default in Exchange Online now)
Set-Mailbox -Identity "alice.johnson@victorlab.onmicrosoft.com" -AuditEnabled $true

# Search audit log for mailbox access
Search-MailboxAuditLog `
    -Identity "alice.johnson@victorlab.onmicrosoft.com" `
    -LogonTypes Delegate, Admin `
    -StartDate (Get-Date).AddDays(-30) `
    -EndDate (Get-Date) `
    -ShowDetails

# Get mailbox statistics (size, item count)
Get-EXOMailboxStatistics -Identity "alice.johnson@victorlab.onmicrosoft.com" |
    Select-Object DisplayName, TotalItemSize, ItemCount, LastLogonTime

# Report: All mailboxes with size
Get-EXOMailbox | ForEach-Object {
    $stats = Get-EXOMailboxStatistics -Identity $_.UserPrincipalName -ErrorAction SilentlyContinue
    [PSCustomObject]@{
        User = $_.DisplayName
        Email = $_.PrimarySmtpAddress
        SizeMB = [math]::Round($stats.TotalItemSize.Value.ToMB(), 1)
        Items = $stats.ItemCount
        LastLogon = $stats.LastLogonTime
    }
} | Sort-Object SizeMB -Descending | Format-Table
```

---

## Joiner/Mover/Leaver Checklist

### New Joiner
```powershell
# 1. Create mailbox (auto-created when user is licensed)
# 2. Add to relevant distribution groups
Add-DistributionGroupMember -Identity "allstaff" -Member "new.user@victorlab.onmicrosoft.com"
Add-DistributionGroupMember -Identity "sales-team" -Member "new.user@victorlab.onmicrosoft.com"

# 3. Set manager's name in address book
Set-Mailbox -Identity "new.user@victorlab.onmicrosoft.com" -Office "Zürich HQ"
```

### Leaver
```powershell
# 1. Set out-of-office
# 2. Forward to manager (30 days)
# 3. Remove from all distribution groups
Get-DistributionGroup | ForEach-Object {
    if (Get-DistributionGroupMember $_.Identity | Where-Object {$_.PrimarySmtpAddress -eq "leaver@victorlab.onmicrosoft.com"}) {
        Remove-DistributionGroupMember -Identity $_.Identity -Member "leaver@victorlab.onmicrosoft.com" -Confirm:$false
        Write-Host "Removed from: $($_.Name)"
    }
}

# 4. Block sign-in
Update-MgUser -UserId "leaver@victorlab.onmicrosoft.com" -AccountEnabled:$false

# 5. Revoke all active sessions immediately
Revoke-MgUserSignInSession -UserId "leaver@victorlab.onmicrosoft.com"

# 6. Convert mailbox to shared (after forwarding period)
Set-Mailbox -Identity "leaver@victorlab.onmicrosoft.com" -Type Shared

# 7. Remove licence (mailbox stays as shared, no licence needed ≤50GB)
```
