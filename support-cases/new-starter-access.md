# New starter missing Microsoft 365 access

A new starter can sign in to Windows, but cannot open Outlook or Teams.

## Checks

- Confirm the start date and requested access against the onboarding request.
- Check that the account is enabled and has the expected profile details, group membership, and group-based licence.
- In Exchange Online, check whether the mailbox has been created. If provisioning is still in progress, note it and check again before changing assignments.
- If the request includes a managed device, check its Intune enrollment, last check-in, and compliance status.
- Grant only the access that was requested. An Outlook issue is not a reason to add an admin role.

## Close the ticket

Ask the user to sign in and open Outlook. Note any remaining provisioning delay and who is following it up. Don't put passwords or MFA codes in the ticket.
