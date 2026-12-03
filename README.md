# Microsoft 365 Admin Lab

A practical reference for Microsoft Entra ID, Conditional Access, Exchange Online, Intune, and common first- and second-line support cases. The guides explain the checks, configuration choices, and least-privilege reasoning behind each exercise.

This repository is a learning lab, not a record of an active production tenant. Examples use fictional people and tenant names. No live configuration is applied by the repository.

## Lab areas

- [Entra ID](entra-id/entra-id-guide.md): users, groups, role assignments, SSPR, and audit logs.
- [Conditional Access](conditional-access/conditional-access-policies.md): policy intent, report-only checks, exclusions, and rollout considerations.
- [Exchange Online](exchange/exchange-online-guide.md): mailboxes, shared mailboxes, mail flow, and joiner/mover/leaver tasks.
- [Intune](intune/intune-guide.md): compliance, configuration profiles, application deployment, and mobile application protection.
- [Support scenarios](#support-cases): sign-in, onboarding access, and device compliance troubleshooting.
- [Read-only Graph inventory](scripts/Get-TenantInventory.ps1): export user and group metadata to local CSV files.

## Reproduce the read-only inventory

Install the Microsoft Graph PowerShell modules, then run:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
./scripts/Get-TenantInventory.ps1 -OutputDirectory ./inventory
```

The script requests the delegated `User.Read.All` and `Group.Read.All` read scopes and does not create, update, or remove directory objects. Graph may require an administrator to approve these permissions. The resulting CSV files contain directory information: store them securely and keep them out of Git. Add `-WhatIf` to preview the local export action.

The guides include separate write-capable examples for learning. Review the requested scope, account, and intended changes before running any such command in a tenant.

## Developer sandbox availability

Microsoft 365 Developer Program access is eligibility-based; not every member receives a subscription. Microsoft says new developer sandboxes are renewable every 60 days based on qualifying development activity. Legacy sandboxes are being retired; check the Developer Program dashboard for a legacy label and expiry date, and back up needed data before it expires. See the [current Microsoft FAQ](https://learn.microsoft.com/en-us/office/developer-program/microsoft-365-developer-program-faq) and the [sandbox retirement announcement](https://devblogs.microsoft.com/microsoft365dev/microsoft-365-developer-program-updates-new-sandbox-options-and-retirement-of-legacy-sandboxes/) before planning a lab.

## Support cases

- [Microsoft 365 sign-in issue](support-cases/microsoft-365-sign-in.md)
- [New starter access](support-cases/new-starter-access.md)
- [Device compliance blocks an admin](support-cases/compliant-device-access.md)

## Checks

Run `python -m pip install pytest` and `python -m pytest -q` to validate local documentation links, remove known placeholder passwords, and check the read-only script's scope. GitHub Actions also parses the PowerShell script for syntax. The script needs a real tenant and Graph modules to perform an export; no live tenant operation runs in CI.

## References

- [Microsoft 365 Admin documentation](https://learn.microsoft.com/en-us/microsoft-365/admin/)
- [Microsoft Entra documentation](https://learn.microsoft.com/en-us/entra/identity/)
- [Microsoft Intune documentation](https://learn.microsoft.com/en-us/mem/intune/)
- [Conditional Access documentation](https://learn.microsoft.com/en-us/entra/identity/conditional-access/)
- [Exchange Online PowerShell](https://learn.microsoft.com/en-us/powershell/exchange/exchange-online-powershell)
