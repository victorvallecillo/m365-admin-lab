# Support case: Microsoft 365 sign-in issue

> **Type:** Simulated lab exercise. Use a fictional lab account only.

## Report

A user can open one Microsoft 365 app but receives an access or MFA error when trying to use another. The report includes the app, approximate time, device, and error text. Never ask for the user's password or verification code.

## Triage

1. Confirm the user's identity through the lab's approved process, then check that the account is enabled and has the expected licence and group memberships.
2. In Entra ID sign-in logs, find the matching attempt. Record the application, failure reason, MFA result, and Conditional Access evaluation.
3. Check whether the policy that appears in the log is enabled or report-only. A report-only result does not itself block the sign-in.
4. If the access decision depends on device state, check the matching Intune device record, its compliance status, policy assignment, and last check-in.
5. Make the smallest approved correction: for example, restore an intended group assignment or ask the user to sync an enrolled device. Avoid broad policy exclusions.

## Verify and document

Ask the user to retry the same app. Close the case when access succeeds and the sign-in record shows the expected policy result. Note the symptom, checks, change, and outcome without recording secrets.

## Lab notes

This is a practice workflow, not a claim about a real incident. The result depends on the policies actually enabled in the sandbox.
