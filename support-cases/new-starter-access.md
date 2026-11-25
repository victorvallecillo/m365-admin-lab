# Support case: new starter cannot access Microsoft 365

> **Type:** Simulated lab exercise. Use a fictional person and account in the developer sandbox.

## Report

A new starter can sign in to Windows but cannot use Outlook or Teams on their first day.

## Triage

1. Confirm the expected start date, manager, department, and requested access from the approved onboarding request.
2. Check that the account exists, is enabled, and has the expected profile attributes. Confirm that it belongs to the intended groups and that the documented group-based licence assignment has completed.
3. In Exchange Online, check whether the user's mailbox is present. If provisioning is still pending, record that and recheck before changing assignments.
4. If a managed device is part of the request, check its Intune enrollment, last check-in, and compliance status.
5. Grant only the access requested and approved. Do not add permanent admin roles to solve a mailbox or sign-in problem.

## Verify and document

Test the user's sign-in and Outlook access with the lab account, then confirm the required device state if the exercise includes a managed device. Record what was checked and any remaining provisioning delay. Never put passwords or MFA codes in the ticket.

## Lab notes

The account and onboarding request are fictional. This exercise demonstrates a support sequence; it does not represent a production onboarding or a measured resolution time.
